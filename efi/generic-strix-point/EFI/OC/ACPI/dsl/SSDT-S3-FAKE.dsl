/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20200925 (64-bit version)
 * Copyright (c) 2000 - 2020 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of SSDT-S3-FAKE.aml, Sat Nov 28 21:41:39 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x00000040 (64)
 *     Revision         0x02
 *     Checksum         0xA8
 *     OEM ID           "STRIX"
 *     OEM Table ID     "S3FAKE"
 *     OEM Revision     0x00000001 (1)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20200925 (538970405)
 */
DefinitionBlock ("", "SSDT", 2, "STRIX", "S3FAKE", 0x00000001)
{
    If (_OSI ("Darwin"))
    {
        Name (_S3, Package (0x04)  // _S3_: S3 System State
        {
            0x03, 
            0x03, 
            Zero, 
            Zero
        })
    }
}

