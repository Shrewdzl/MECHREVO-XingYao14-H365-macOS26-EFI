#!/usr/bin/env python3
import argparse
import pathlib
import plistlib
import sys

SUPPORTED_CORES = {
    8: 0x08,
    10: 0x0A,
    12: 0x0C,
    16: 0x10,
}

EXPECTED_PREFIXES = (
    0xB8,
    0xBA,
    0xBA,
    0xBA,
)

EXPECTED_FIND_PREFIX = bytes.fromhex("c1e81a")


def resolve_default_config_path() -> pathlib.Path:
    script_dir = pathlib.Path(__file__).resolve().parent
    return script_dir.parent / "EFI" / "OC" / "config.plist"


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Update AMD Vanilla cpuid_cores_per_package patches in OpenCore config.plist."
    )
    parser.add_argument(
        "cores",
        type=int,
        choices=sorted(SUPPORTED_CORES.keys()),
        help="Physical CPU core count (8, 10, 12, or 16).",
    )
    parser.add_argument(
        "--config",
        type=pathlib.Path,
        default=resolve_default_config_path(),
        help="Path to OpenCore config.plist.",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Show updated patch bytes without modifying config.plist.",
    )
    return parser.parse_args()


def patch_core_count(config_path: pathlib.Path, core_count: int, dry_run: bool) -> int:
    if not config_path.is_file():
        print(f"Error: config.plist not found at {config_path}", file=sys.stderr)
        return 1

    with config_path.open("rb") as input_handle:
        config_data = plistlib.load(input_handle)

    kernel_section = config_data.get("Kernel", {})
    kernel_patches = kernel_section.get("Patch", [])
    if len(kernel_patches) < 4:
        print("Error: Kernel -> Patch has fewer than 4 entries.", file=sys.stderr)
        return 1

    core_byte = SUPPORTED_CORES[core_count]
    change_records = []

    for patch_index in range(4):
        patch_entry = kernel_patches[patch_index]
        patch_base = patch_entry.get("Base", "")
        patch_find = patch_entry.get("Find", b"")
        patch_replace = patch_entry.get("Replace", b"")
        expected_opcode = EXPECTED_PREFIXES[patch_index]

        if patch_base != "_cpuid_set_info":
            print(
                f"Error: Kernel -> Patch[{patch_index}] Base mismatch: {patch_base!r}",
                file=sys.stderr,
            )
            return 1
        if not isinstance(patch_find, bytes) or not patch_find.startswith(EXPECTED_FIND_PREFIX):
            print(
                f"Error: Kernel -> Patch[{patch_index}] Find prefix mismatch.",
                file=sys.stderr,
            )
            return 1
        if not isinstance(patch_replace, bytes) or len(patch_replace) < 5 or patch_replace[0] != expected_opcode:
            print(
                f"Error: Kernel -> Patch[{patch_index}] Replace format mismatch.",
                file=sys.stderr,
            )
            return 1

        updated_replace = bytearray(patch_replace)
        updated_replace[1] = core_byte
        updated_bytes = bytes(updated_replace)
        change_records.append(
            (
                patch_index,
                patch_entry.get("Comment", ""),
                patch_replace.hex(),
                updated_bytes.hex(),
            )
        )
        patch_entry["Replace"] = updated_bytes

    if not dry_run:
        with config_path.open("wb") as output_handle:
            plistlib.dump(config_data, output_handle, sort_keys=False)

    mode_label = "DRY-RUN" if dry_run else "UPDATED"
    print(f"[{mode_label}] {config_path} -> {core_count} cores (0x{core_byte:02X})")
    for patch_index, patch_comment, before_hex, after_hex in change_records:
        print(f"  Patch[{patch_index:02d}] {before_hex} -> {after_hex} | {patch_comment}")
    return 0


def main() -> int:
    args = parse_arguments()
    return patch_core_count(args.config, args.cores, args.dry_run)


if __name__ == "__main__":
    raise SystemExit(main())
