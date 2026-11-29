#include <IOKit/IOService.h>
#include <IOKit/IOLib.h>
#include <IOKit/IOWorkLoop.h>
#include <IOKit/IOEventSource.h>
#include <IOKit/IOFilterInterruptEventSource.h>
#include <IOKit/IODeviceTreeSupport.h>
#include <IOKit/IOLocks.h>
#include <IOKit/IOMessage.h>
#include <IOKit/pwr_mgt/RootDomain.h>
#include <IOKit/pci/IOPCIDevice.h>
#include <libkern/c++/OSData.h>
#include <libkern/c++/OSNumber.h>
#include <libkern/version.h>
#include <kern/clock.h>
#include <kern/thread.h>
#include <pexpert/pexpert.h>

extern "C" int snprintf(char *, size_t, const char *, ...);
extern "C" size_t strlen(const char *);

class ItlXhciKick : public IOService {
    OSDeclareDefaultStructors(ItlXhciKick)
public:
    bool start(IOService *provider) override;
};

OSDefineMetaClassAndStructors(ItlXhciKick, IOService)

namespace {

constexpr int kMaxCtl = 8;
constexpr uint64_t kRescanNs = 3000000000ULL;
constexpr uint64_t kArmNs = 3000000000ULL;

constexpr size_t kVtIsoFilter = 0xbb8;
constexpr size_t kVtIsoAction = 0xbc0;
constexpr size_t kOffIsoInterrupter = 0xe50;

constexpr uint64_t kResumeDelayNs = 2000000000ULL;
constexpr uint32_t kPauseSleepMs = 50;
constexpr uint32_t kMaxPauseTicks = 6000;
constexpr uint32_t kCapWillChange = 1;
constexpr uint32_t kCapDidChange = 2;
constexpr uint32_t kCapCPU = 1;

typedef bool (*IsoFilterFn)(OSObject *xhci, IOFilterInterruptEventSource *src);

struct Ctl {
    IOService *svc;
    IOService *prov;
    IOWorkLoop *wl;
    uint64_t t0;
    uint32_t kicks;
    uint32_t sig;
    uint32_t zero;
    uint32_t iso;
    IsoFilterFn isoFilter;
    int isoState;
    bool armed;
    bool off;
};

struct KickArgs {
    IOWorkLoop *wl;
    IOService *prov;
    IOService *svc;
    IsoFilterFn isoFilter;
    uint32_t sig;
    uint32_t iso;
    bool shut;
    bool off;
    uint16_t cmd;
};

Ctl gCtl[kMaxCtl];
int gNumCtl;
ItlXhciKick *gSelf;

IOLock *gPzLock;
IONotifier *gPzNotifier;
volatile uint32_t gPaused;
volatile uint32_t gInWork;
volatile uint32_t gShuttingDown;
volatile uint32_t gGuardPending;
uint32_t gPzEnabled = 1;
uint64_t gPausedAt;
uint64_t gResumeAt;
uint32_t gPausedTicks;
uint32_t gPauses, gResumes, gTimeouts, gDrainMiss, gSkipped, gLastMsg, gShutdownEvents, gCtlOff;
uint64_t gLastPauseMs, gLastResumeMs;

bool guardWrite(const char *val);

struct WorkLoopPeek : public IOWorkLoop {
    static IOEventSource *chain(IOWorkLoop *wl) { return static_cast<WorkLoopPeek *>(wl)->eventChain; }
};

struct EventSourcePeek : public IOEventSource {
    static IOEventSource *next(IOEventSource *es) { return static_cast<EventSourcePeek *>(es)->getNext(); }
};

uint64_t nowNs()
{
    uint64_t ns = 0;
    absolutetime_to_nanoseconds(mach_absolute_time(), &ns);
    return ns;
}

// Sleep/wake awareness (0.2.3):
// - S4 sleep/wake: pause XHCI kicks and NVRAM writes from sleep entry until 2 s after wake.
// - Shutdown/restart/paging-off: latch gShuttingDown=1, NEVER pause XHCI kicks (even if a follow-up
//   CapabilityChange arrives), and if already paused immediately unpause; only suppress NVRAM writes.
// - 0.2.3: while shutting down, a controller whose PCI function has lost memory decode or bus mastering
//   (AppleUSBXHCIPCI powered it down) is never kicked again; a guard still "armed" is settled to "ok"
//   before NVRAM writes are muted, so a restart inside the first 65 s no longer trips it.
void pzMarkShutdown(uint32_t msg)
{
    if (!gPzLock) return;
    if (__atomic_exchange_n(&gGuardPending, 0u, __ATOMIC_SEQ_CST) && !__atomic_load_n(&gShuttingDown, __ATOMIC_SEQ_CST)) {
        guardWrite("ok");
        if (gSelf) gSelf->setProperty("IsoGuard", "ok");
        IOLog("ItlXhciKick: iso guard settled to ok at shutdown\n");
    }
    IOLockLock(gPzLock);
    const bool was = __atomic_load_n(&gShuttingDown, __ATOMIC_SEQ_CST) != 0;
    __atomic_store_n(&gShuttingDown, 1u, __ATOMIC_SEQ_CST);
    __atomic_store_n(&gPaused, 0u, __ATOMIC_SEQ_CST);
    gResumeAt = 0;
    gPausedTicks = 0;
    gLastMsg = msg;
    if (!was) gShutdownEvents++;
    IOLockUnlock(gPzLock);
    if (!was) IOLog("ItlXhciKick: shutdown/restart (msg 0x%x): kicking until each XHCI powers down, NVRAM writes muted\n", msg);
}

void pzPause(uint32_t msg)
{
    if (!gPzEnabled || !gPzLock) return;
    if (__atomic_load_n(&gShuttingDown, __ATOMIC_SEQ_CST)) return;
    IOLockLock(gPzLock);
    if (__atomic_load_n(&gShuttingDown, __ATOMIC_SEQ_CST)) {
        IOLockUnlock(gPzLock);
        return;
    }
    const bool was = __atomic_load_n(&gPaused, __ATOMIC_SEQ_CST) != 0;
    __atomic_store_n(&gPaused, 1u, __ATOMIC_SEQ_CST);
    gResumeAt = 0;
    gPausedTicks = 0;
    gLastMsg = msg;
    if (!was) {
        gPausedAt = nowNs();
        gLastPauseMs = gPausedAt / 1000000ULL;
        gPauses++;
    }
    IOLockUnlock(gPzLock);
    for (int waitIdx = 0; waitIdx < 500 && __atomic_load_n(&gInWork, __ATOMIC_SEQ_CST); waitIdx++) IOSleep(1);
    if (__atomic_load_n(&gInWork, __ATOMIC_SEQ_CST)) gDrainMiss++;
    if (!was) IOLog("ItlXhciKick: paused for system sleep (msg 0x%x)\n", msg);
}

void pzScheduleResume(uint32_t msg)
{
    if (!gPzLock) return;
    IOLockLock(gPzLock);
    __atomic_store_n(&gShuttingDown, 0u, __ATOMIC_SEQ_CST);
    if (__atomic_load_n(&gPaused, __ATOMIC_SEQ_CST)) {
        gResumeAt = nowNs() + kResumeDelayNs;
        gLastMsg = msg;
    }
    IOLockUnlock(gPzLock);
}

bool pzRunning()
{
    if (!__atomic_load_n(&gPaused, __ATOMIC_SEQ_CST)) return true;
    bool resumed = false;
    bool timedOut = false;
    uint64_t pausedFor = 0;
    IOLockLock(gPzLock);
    const uint64_t now = nowNs();
    if (__atomic_load_n(&gPaused, __ATOMIC_SEQ_CST)) {
        pausedFor = now > gPausedAt ? now - gPausedAt : 0;
        if (gResumeAt) {
            if (now >= gResumeAt) resumed = true;
        } else {
            gPausedTicks++;
            if (gPausedTicks >= kMaxPauseTicks) timedOut = true;
        }
        if (resumed || timedOut) {
            __atomic_store_n(&gPaused, 0u, __ATOMIC_SEQ_CST);
            gResumeAt = 0;
            gPausedTicks = 0;
            gResumes++;
            if (timedOut) gTimeouts++;
            gLastResumeMs = now / 1000000ULL;
        }
    } else {
        resumed = true;
    }
    IOLockUnlock(gPzLock);
    if (pausedFor && (resumed || timedOut))
        IOLog("ItlXhciKick: resumed after %llu ms awake time (%s)\n", pausedFor / 1000000ULL, timedOut ? "timeout" : "wake");
    return resumed || timedOut;
}

IOReturn pzHandler(void *, void *, UInt32 messageType, IOService *, void *arg, vm_size_t argSize)
{
    switch (messageType) {
    case kIOMessageSystemCapabilityChange:
        if (arg && argSize >= 0x18) {
            const uint32_t *capParams = static_cast<const uint32_t *>(arg);
            const uint32_t flags = capParams[2], from = capParams[4], to = capParams[5];
            if ((flags & kCapWillChange) && (from & kCapCPU) && !(to & kCapCPU)) pzPause(messageType);
            else if ((flags & kCapDidChange) && (to & kCapCPU)) pzScheduleResume(messageType);
        }
        break;
    case kIOMessageSystemWillSleep:
        pzPause(messageType);
        break;
    case kIOMessageSystemWillPowerOff:
    case kIOMessageSystemWillRestart:
    case kIOMessageSystemPagingOff:
        pzMarkShutdown(messageType);
        break;
    case kIOMessageSystemWillNotSleep:
    case kIOMessageSystemHasPoweredOn:
        pzScheduleResume(messageType);
        break;
    default:
        break;
    }
    return kIOReturnSuccess;
}

void pzRegister()
{
    if (gPzNotifier || !gPzEnabled || !gPzLock) return;
    IOPMrootDomain *root = IOService::getPMRootDomain();
    if (!root) return;
    gPzNotifier = root->registerInterest(gIOPriorityPowerStateInterest, pzHandler, gSelf, nullptr);
    IOLog("ItlXhciKick: sleep/wake pause %s\n", gPzNotifier ? "registered" : "registration failed");
}

bool findBytes(const uint8_t *code, size_t len, const uint8_t *pat, size_t plen)
{
    for (size_t i = 0; i + plen <= len; i++) {
        size_t j = 0;
        while (j < plen && code[i + j] == pat[j]) j++;
        if (j == plen) return true;
    }
    return false;
}

int resolveIsoFilter(IOService *svc, IsoFilterFn *out)
{
    *out = nullptr;
    if (version_major != 25) return -1;
    if (!svc->metaCast("AppleUSBXHCI")) return -2;
    void **vt = *reinterpret_cast<void ***>(svc);
    if (!vt) return -3;
    const uint8_t *filter = static_cast<const uint8_t *>(vt[kVtIsoFilter / sizeof(void *)]);
    const uint8_t *action = static_cast<const uint8_t *>(vt[kVtIsoAction / sizeof(void *)]);
    if (!filter || !action) return -3;
    static const uint8_t pLoadIntr[] = {0x48, 0x8b, 0xbb, 0x50, 0x0e, 0x00, 0x00, 0x48, 0x8b, 0x07, 0xff, 0x90, 0x60, 0x01, 0x00, 0x00};
    static const uint8_t pPending[] = {0xff, 0x90, 0x68, 0x01, 0x00, 0x00};
    static const uint8_t pSpinLock[] = {0x48, 0x8b, 0x9b, 0x10, 0x0f, 0x00, 0x00};
    static const uint8_t pTestBit2[] = {0xf7, 0x83, 0xc8, 0x0e, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00};
    static const uint8_t pCallFilter[] = {0xff, 0x91, 0xb8, 0x0b, 0x00, 0x00};
    if (!findBytes(filter, 0x100, pLoadIntr, sizeof(pLoadIntr))) return -4;
    if (!findBytes(filter, 0x100, pPending, sizeof(pPending))) return -4;
    if (!findBytes(filter, 0x100, pSpinLock, sizeof(pSpinLock))) return -4;
    if (!findBytes(action, 0x80, pTestBit2, sizeof(pTestBit2))) return -5;
    if (!findBytes(action, 0x300, pCallFilter, sizeof(pCallFilter))) return -5;
    *out = reinterpret_cast<IsoFilterFn>(const_cast<uint8_t *>(filter));
    return 1;
}

IOReturn kickAction(OSObject *, void *arg0, void *, void *, void *)
{
    KickArgs *a = static_cast<KickArgs *>(arg0);
    if (a->shut) {
        IOPCIDevice *pci = OSDynamicCast(IOPCIDevice, a->prov);
        if (!pci || pci->isInactive() || a->svc->isInactive()) {
            a->off = true;
            return kIOReturnSuccess;
        }
        const uint16_t cmd = pci->configRead16(kIOPCIConfigCommand);
        a->cmd = cmd;
        if (cmd == 0xffff || (cmd & (kIOPCICommandMemorySpace | kIOPCICommandBusMaster)) != (kIOPCICommandMemorySpace | kIOPCICommandBusMaster)) {
            a->off = true;
            return kIOReturnSuccess;
        }
    }
    bool isoDone = false;
    for (IOEventSource *es = WorkLoopPeek::chain(a->wl); es; es = EventSourcePeek::next(es)) {
        IOFilterInterruptEventSource *src = OSDynamicCast(IOFilterInterruptEventSource, es);
        if (!src || src->getProvider() != a->prov) continue;
        if (a->isoFilter && !isoDone) {
            isoDone = true;
            void *intr = *reinterpret_cast<void **>(reinterpret_cast<uint8_t *>(a->svc) + kOffIsoInterrupter);
            if (intr && !a->svc->isInactive()) {
                a->isoFilter(a->svc, src);
                a->iso++;
            }
        }
        src->signalInterrupt();
        a->sig++;
    }
    return kIOReturnSuccess;
}

bool isAmd(IOService *prov)
{
    if (!prov) return false;
    OSData *vid = OSDynamicCast(OSData, prov->getProperty("vendor-id"));
    if (!vid || vid->getLength() < 2) return false;
    return *static_cast<const uint16_t *>(vid->getBytesNoCopy()) == 0x1022;
}

void rescan(uint32_t all, uint32_t isoOn)
{
    OSDictionary *match = IOService::serviceMatching("AppleUSBXHCIPCI");
    if (!match) return;
    OSIterator *it = IOService::getMatchingServices(match);
    match->release();
    if (!it) return;
    while (OSObject *obj = it->getNextObject()) {
        IOService *svc = OSDynamicCast(IOService, obj);
        if (!svc || svc->isInactive()) continue;
        bool known = false;
        for (int i = 0; i < gNumCtl; i++) if (gCtl[i].svc == svc) known = true;
        if (known || gNumCtl >= kMaxCtl) continue;
        IOService *prov = svc->getProvider();
        if (!all && !isAmd(prov)) continue;
        IOWorkLoop *wl = svc->getWorkLoop();
        if (!wl) continue;
        svc->retain();
        wl->retain();
        Ctl &c = gCtl[gNumCtl];
        c.svc = svc;
        c.prov = prov;
        c.wl = wl;
        c.t0 = nowNs();
        c.kicks = c.sig = c.zero = c.iso = 0;
        c.armed = false;
        c.off = false;
        c.isoFilter = nullptr;
        c.isoState = isoOn ? resolveIsoFilter(svc, &c.isoFilter) : 0;
        IOLog("ItlXhciKick: c%d %s iso=%d\n", gNumCtl, svc->getName(), c.isoState);
        gNumCtl++;
    }
    it->release();
}

void publish(uint64_t now, uint64_t start, uint32_t period, bool toNvram)
{
    char buf[256];
    int n = snprintf(buf, sizeof(buf), "kick up=%us p=%uus v2", static_cast<unsigned>((now - start) / 1000000000ULL), period);
    for (int i = 0; i < gNumCtl && n > 0 && n < static_cast<int>(sizeof(buf)) - 48; i++) {
        n += snprintf(buf + n, sizeof(buf) - static_cast<size_t>(n), " c%d:%u/%u/%u/i%u%s", i, gCtl[i].kicks, gCtl[i].sig, gCtl[i].zero,
                      gCtl[i].iso, gCtl[i].isoState == 1 ? "" : "x");
    }
    if (n > 0 && n < static_cast<int>(sizeof(buf)) - 24)
        snprintf(buf + n, sizeof(buf) - static_cast<size_t>(n), " pz%u/%u%s off%u", gPauses, gResumes, gPaused ? "P" : "", gCtlOff);
    if (gSelf) {
        gSelf->setProperty("ItlXhciKickStats", buf);
        char pz[200];
        snprintf(pz, sizeof(pz), "%s enabled=%u notifier=%u pauses=%u resumes=%u timeouts=%u drainmiss=%u skipped=%u nonvram=%u/%u last=0x%x pause@%llums resume@%llums",
                 gPaused ? "paused" : "run", gPzEnabled, gPzNotifier ? 1u : 0u, gPauses, gResumes, gTimeouts, gDrainMiss, gSkipped,
                 __atomic_load_n(&gShuttingDown, __ATOMIC_SEQ_CST), gShutdownEvents, gLastMsg,
                 gLastPauseMs, gLastResumeMs);
        gSelf->setProperty("PowerPause", pz);
        for (int i = 0; i < gNumCtl; i++) {
            char key[32];
            snprintf(key, sizeof(key), "IsoFix-c%d", i);
            gSelf->setProperty(key, static_cast<unsigned long long>(static_cast<int64_t>(gCtl[i].isoState)), 32);
        }
    }
    if (!toNvram || __atomic_load_n(&gShuttingDown, __ATOMIC_SEQ_CST)) return;
    IORegistryEntry *opts = IORegistryEntry::fromPath("/options", gIODTPlane);
    if (!opts) return;
    OSData *d = OSData::withBytes(buf, static_cast<unsigned>(strlen(buf)));
    if (d) {
        opts->setProperty("itlz0", d);
        d->release();
    }
    opts->setProperty("IONVRAM-FORCESYNCNOW-PROPERTY", "itlz0");
    opts->release();
}

bool guardRead(char *out, size_t len)
{
    out[0] = 0;
    IORegistryEntry *opts = IORegistryEntry::fromPath("/options", gIODTPlane);
    if (!opts) return false;
    OSData *d = OSDynamicCast(OSData, opts->getProperty("itlkickiso-guard"));
    if (d && d->getLength() > 0) {
        size_t n = d->getLength() < len - 1 ? d->getLength() : len - 1;
        const char *b = static_cast<const char *>(d->getBytesNoCopy());
        for (size_t i = 0; i < n; i++) out[i] = b[i];
        out[n] = 0;
    }
    opts->release();
    return true;
}

bool guardWrite(const char *val)
{
    if (__atomic_load_n(&gShuttingDown, __ATOMIC_SEQ_CST)) return false;
    IORegistryEntry *opts = IORegistryEntry::fromPath("/options", gIODTPlane);
    if (!opts) return false;
    OSData *d = OSData::withBytes(val, static_cast<unsigned>(strlen(val)));
    bool ok = false;
    if (d) {
        ok = opts->setProperty("itlkickiso-guard", d);
        d->release();
    }
    opts->setProperty("IONVRAM-FORCESYNCNOW-PROPERTY", "itlkickiso-guard");
    opts->release();
    return ok;
}

bool sameStr(const char *a, const char *b)
{
    while (*a && *a == *b) { a++; b++; }
    return *a == *b;
}

void worker(void *, wait_result_t)
{
    uint32_t period = 1000;
    uint32_t all = 0;
    uint32_t isoOn = 1;
    PE_parse_boot_argn("itlkick", &period, sizeof(period));
    PE_parse_boot_argn("itlkickall", &all, sizeof(all));
    PE_parse_boot_argn("itlkickiso", &isoOn, sizeof(isoOn));
    if (period == 0) {
        IOLog("ItlXhciKick: itlkick=0, off\n");
        return;
    }
    if (period < 200) period = 200;
    IOLog("ItlXhciKick 0.2.3: period %uus, iso fix %s, sleep pause %s (resumeDelay=%llums, shutdownKick=until-powered-down)\n",
          period, isoOn ? "requested" : "off", gPzEnabled ? "on" : "off", kResumeDelayNs / 1000000ULL);
    int guard = isoOn ? 0 : -1;
    uint64_t guardOkAt = 0;
    if (gSelf) gSelf->setProperty("IsoGuard", isoOn ? "pending" : "off");
    const uint64_t start = nowNs();
    uint64_t lastScan = 0;
    uint64_t lastPub = 0;
    uint64_t lastNvram = 0;
    for (;;) {
        uint64_t now = nowNs();
        const bool run = pzRunning();
        if (!run) {
            IOSleep(kPauseSleepMs);
            continue;
        }
        if (!gPzNotifier && gPzEnabled && now - lastScan > kRescanNs) pzRegister();
        if (run && now - lastScan > kRescanNs) {
            rescan(all, isoOn);
            lastScan = now;
        }
        for (int i = 0; run && i < gNumCtl; i++) {
            Ctl &c = gCtl[i];
            if (!c.svc || c.off) continue;
            if (c.svc->isInactive()) {
                c.wl->release();
                c.svc->release();
                c.svc = nullptr;
                c.wl = nullptr;
                continue;
            }
            if (!c.armed) {
                if (now - c.t0 < kArmNs) continue;
                c.armed = true;
            }
            __atomic_fetch_add(&gInWork, 1u, __ATOMIC_SEQ_CST);
            if (__atomic_load_n(&gPaused, __ATOMIC_SEQ_CST)) {
                __atomic_fetch_sub(&gInWork, 1u, __ATOMIC_SEQ_CST);
                gSkipped++;
                break;
            }
            const bool shut = __atomic_load_n(&gShuttingDown, __ATOMIC_SEQ_CST) != 0;
            KickArgs a = {c.wl, c.prov, c.svc, (guard == 1 && c.isoState == 1) ? c.isoFilter : nullptr, 0, 0, shut, false, 0};
            c.wl->runAction(kickAction, nullptr, &a);
            __atomic_fetch_sub(&gInWork, 1u, __ATOMIC_SEQ_CST);
            if (a.off) {
                c.off = true;
                gCtlOff++;
                IOLog("ItlXhciKick: c%d powered down during shutdown (PCI cmd 0x%04x): kicks stopped\n", i, a.cmd);
                continue;
            }
            c.kicks++;
            c.iso += a.iso;
            if (a.sig) c.sig += a.sig;
            else c.zero++;
        }
        if (run && guard == 0 && now - start > 5000000000ULL) {
            __atomic_fetch_add(&gInWork, 1u, __ATOMIC_SEQ_CST);
            if (!__atomic_load_n(&gPaused, __ATOMIC_SEQ_CST)) {
                char prev[32];
                const char *state = nullptr;
                if (!guardRead(prev, sizeof(prev))) {
                    if (now - start > 60000000000ULL) { guard = -1; state = "no-nvram"; }
                } else if (sameStr(prev, "armed") || sameStr(prev, "tripped")) {
                    guard = -1;
                    state = "tripped";
                    guardWrite("tripped");
                } else if (!guardWrite("armed")) {
                    guard = -1;
                    state = "write-failed";
                } else {
                    guard = 1;
                    state = "armed";
                    guardOkAt = now + 60000000000ULL;
                    __atomic_store_n(&gGuardPending, 1u, __ATOMIC_SEQ_CST);
                }
                if (state) {
                    IOLog("ItlXhciKick: iso guard %s\n", state);
                    if (gSelf) gSelf->setProperty("IsoGuard", state);
                }
            }
            __atomic_fetch_sub(&gInWork, 1u, __ATOMIC_SEQ_CST);
        }
        if (run && guard == 1 && guardOkAt && now > guardOkAt) {
            __atomic_fetch_add(&gInWork, 1u, __ATOMIC_SEQ_CST);
            if (!__atomic_load_n(&gPaused, __ATOMIC_SEQ_CST)) {
                guardOkAt = 0;
                if (__atomic_exchange_n(&gGuardPending, 0u, __ATOMIC_SEQ_CST)) {
                    guardWrite("ok");
                    if (gSelf) gSelf->setProperty("IsoGuard", "ok");
                }
            }
            __atomic_fetch_sub(&gInWork, 1u, __ATOMIC_SEQ_CST);
        }
        if (run && now - lastPub > 2000000000ULL) {
            __atomic_fetch_add(&gInWork, 1u, __ATOMIC_SEQ_CST);
            if (!__atomic_load_n(&gPaused, __ATOMIC_SEQ_CST)) {
                uint64_t nvInterval = (now - start) < 120000000000ULL ? 10000000000ULL : 60000000000ULL;
                bool nv = now - lastNvram > nvInterval;
                publish(now, start, period, nv);
                if (nv) lastNvram = now;
                lastPub = now;
            }
            __atomic_fetch_sub(&gInWork, 1u, __ATOMIC_SEQ_CST);
        }
        if (period >= 1000) IOSleep(period / 1000);
        else IODelay(period);
    }
}

}

bool ItlXhciKick::start(IOService *provider)
{
    if (!IOService::start(provider)) return false;
    gSelf = this;
    uint32_t pz = 1;
    if (PE_parse_boot_argn("itlkickpz", &pz, sizeof(pz)) && pz == 0) gPzEnabled = 0;
    gPzLock = IOLockAlloc();
    pzRegister();
    IOLog("ItlXhciKick 0.2.3: sleep/wake pause %s (shutdown/restart kicks until each XHCI powers down)\n", !gPzEnabled ? "off (itlkickpz=0)" : (gPzNotifier ? "on" : "pending"));
    thread_t th = nullptr;
    if (kernel_thread_start(worker, nullptr, &th) == KERN_SUCCESS) thread_deallocate(th);
    return true;
}
