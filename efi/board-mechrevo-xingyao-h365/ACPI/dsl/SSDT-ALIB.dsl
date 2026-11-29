/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20200925 (64-bit version)
 * Copyright (c) 2000 - 2020 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of SSDT-ALIB.aml, Sat Nov 28 21:41:39 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x000000A2 (162)
 *     Revision         0x02
 *     Checksum         0xFA
 *     OEM ID           "STRIX"
 *     OEM Table ID     "ALIBFIX"
 *     OEM Revision     0x00000001 (1)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20200925 (538970405)
 */
DefinitionBlock ("", "SSDT", 2, "STRIX", "ALIBFIX", 0x00000001)
{
    External (_SB_.A026, MethodObj)    // 1 Arguments
    External (_SB_.A032, MethodObj)    // 1 Arguments
    External (_SB_.XLIB, MethodObj)    // 2 Arguments

    Scope (_SB)
    {
        Method (ALIB, 2, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                If ((Arg0 == One))
                {
                    \_SB.A026 (DerefOf (Arg1 [0x02]))
                    Return (Zero)
                }

                If ((Arg0 == 0x0C))
                {
                    \_SB.A032 (Arg1)
                    Return (Zero)
                }
            }

            Return (\_SB.XLIB (Arg0, Arg1))
        }
    }
}

