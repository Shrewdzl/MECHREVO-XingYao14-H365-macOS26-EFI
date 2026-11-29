/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20200925 (64-bit version)
 * Copyright (c) 2000 - 2020 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of SSDT-FnKeys.aml, Sat Nov 28 21:41:39 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x0000018A (394)
 *     Revision         0x02
 *     Checksum         0xCA
 *     OEM ID           "STRIX"
 *     OEM Table ID     "FNKEYS"
 *     OEM Revision     0x00000001 (1)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20200925 (538970405)
 */
DefinitionBlock ("", "SSDT", 2, "STRIX", "FNKEYS", 0x00000001)
{
    External (_SB_.PCI0.LPC0.EC0_, DeviceObj)
    External (_SB_.PCI0.LPC0.EC0_.XQ0A, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPC0.EC0_.XQ0B, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPC0.KBC0, DeviceObj)

    Scope (\_SB.PCI0.LPC0.EC0)
    {
        Method (_Q0A, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                Notify (\_SB.PCI0.LPC0.KBC0, 0x0405)
            }
            Else
            {
                \_SB.PCI0.LPC0.EC0.XQ0A ()
            }
        }

        Method (_Q0B, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                Notify (\_SB.PCI0.LPC0.KBC0, 0x0406)
            }
            Else
            {
                \_SB.PCI0.LPC0.EC0.XQ0B ()
            }
        }
    }

    Scope (\_SB.PCI0.LPC0.KBC0)
    {
        Method (RMCF, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Return (Package (0x02)
                {
                    "Keyboard", 
                    Package (0x02)
                    {
                        "Custom ADB Map", 
                        Package (0x02)
                        {
                            Package (0x00){}, 
                            "e052=72"
                        }
                    }
                })
            }

            Return (Package (0x00){})
        }
    }
}

