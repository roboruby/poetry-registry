# frozen_string_literal: true

module Community
  module CultUiHaloDropzone
    # The file-type glyphs a dropzone shows for a file that is not an
    # image, drawn as the original draws them: the Excel, Word,
    # PowerPoint, PDF, Markdown, JSON Schema, CSS and HTML5 marks in their
    # own colours. A plain text file and any other file take Poetry's
    # file-text and file icons instead, which the component renders.
    #
    # Adapted from cult-ui's halo-dropzone (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    module Glyphs
      # The kinds a file is sorted into, in the order the original asks:
      # the HTML and CSS extensions first, then by type and extension.
      KINDS = %w[html css pdf doc sheet txt json md ppt file].freeze

      # Each brand glyph: its svg element's own attributes, and its markup
      # with __P__ where a gradient id takes the caller's prefix.
      MARKUP = {
        # Excel
        "sheet" => [
          'viewBox="0 0 486 500"',
          <<~'SVG'.delete("\n")
          <defs>
          <radialGradient cx="-746.66" cy="781.44" fx="-746.66" fy="781.44" gradientTransform="matrix(-28.32596 -29.80763 -23.11916 21.97986 -2596.39 -38900.31)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__a" r="13.89">
          <stop offset=".06" stop-color="#379539"/>
          <stop offset=".42" stop-color="#297c2d"/>
          <stop offset=".7" stop-color="#15561c"/>
          </radialGradient>
          <radialGradient cx="-773.19" cy="771.25" fx="-773.19" fy="771.25" gradientTransform="matrix(-11.97612 -11.58137 -8.95853 9.26806 -2155.12 -15858.88)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__b" r="13.89">
          <stop offset="0" stop-color="#073b10"/>
          <stop offset=".99" stop-color="#084a13" stop-opacity="0"/>
          </radialGradient>
          <radialGradient cx="-824.11" cy="810.99" fx="-824.11" fy="810.99" gradientTransform="matrix(-9.02 0 0 19.09 -7120.4 -15378.69)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__f" r="13.89">
          <stop offset=".29" stop-color="#4eb43b"/>
          <stop offset="1" stop-color="#72cc61" stop-opacity="0"/>
          </radialGradient>
          <radialGradient cx="-769.14" cy="808.9" fx="-769.14" fy="808.9" gradientTransform="matrix(-16.9077 -13.68182 13.64112 -16.86345 -23523.37 3309.71)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__h" r="13.89">
          <stop offset=".44" stop-color="#79e96d"/>
          <stop offset="1" stop-color="#d0eb76"/>
          </radialGradient>
          <radialGradient cx="-675.64" cy="793.28" fx="-675.64" fy="793.28" gradientTransform="matrix(15.99196 15.99755 45.54153 -45.54797 -25315.85 47178.18)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__i" r="13.89">
          <stop offset="0" stop-color="#20a85e"/>
          <stop offset=".94" stop-color="#09442a"/>
          </radialGradient>
          <radialGradient cx="-657.62" cy="853.99" fx="-657.62" fy="853.99" gradientTransform="matrix(0 11.2 12.9 0 -10902.85 7734.8)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__j" r="13.89">
          <stop offset=".58" stop-color="#33a662" stop-opacity="0"/>
          <stop offset=".97" stop-color="#98f0b0"/>
          </radialGradient>
          <linearGradient gradientTransform="matrix(1 0 0 -1 0 502)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__c" x1="69.43" x2="260.84" y1="210.33" y2="210.33">
          <stop offset="0" stop-color="#52d17c"/>
          <stop offset=".33" stop-color="#4aa647"/>
          </linearGradient>
          <linearGradient gradientTransform="matrix(1 0 0 -1 0 502)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__d" x1="194.4" x2="194.4" y1="335.33" y2="161.68">
          <stop offset="0" stop-color="#29852f"/>
          <stop offset=".5" stop-color="#4aa647" stop-opacity="0"/>
          </linearGradient>
          <linearGradient gradientTransform="matrix(1 0 0 -1 0 502)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__e" x1="80.49" x2="311.45" y1="297.22" y2="497.54">
          <stop offset="0" stop-color="#66d052"/>
          <stop offset="1" stop-color="#85e972"/>
          </linearGradient>
          <linearGradient gradientTransform="matrix(1 0 0 -1 0 502)" gradientUnits="userSpaceOnUse" id="__P__microsoft_excel__g" x1="182.11" x2="69.43" y1="377" y2="377">
          <stop offset=".18" stop-color="#c0e075" stop-opacity="0"/>
          <stop offset="1" stop-color="#d1eb95"/>
          </linearGradient>
          </defs>
          <path d="M69.43 159.72c0-34.52 27.98-62.5 62.49-62.5h354.09v361.11c0 23.01-18.65 41.67-41.66 41.67H152.74c-46.01 0-83.31-37.31-83.31-83.33V159.72Z" fill="url(#__P__microsoft_excel__a)"/>
          <path d="M69.43 159.72c0-34.52 27.98-62.5 62.49-62.5h354.09v361.11c0 23.01-18.65 41.67-41.66 41.67H152.74c-46.01 0-83.31-37.31-83.31-83.33V159.72Z" fill="url(#__P__microsoft_excel__b)" fill-opacity=".7"/>
          <path d="M69.43 229.17c0-34.52 27.98-62.5 62.49-62.5h187.46c-23.01 0-41.66 18.66-41.66 41.67v83.33c0 23.01-18.65 41.67-41.66 41.67h-83.31c-46.01 0-83.31 37.31-83.31 83.33v-187.5Z" fill="url(#__P__microsoft_excel__c)"/>
          <path d="M69.43 229.17c0-34.52 27.98-62.5 62.49-62.5h187.46c-23.01 0-41.66 18.66-41.66 41.67v83.33c0 23.01-18.65 41.67-41.66 41.67h-83.31c-46.01 0-83.31 37.31-83.31 83.33v-187.5Z" fill="url(#__P__microsoft_excel__d)" fill-opacity=".3"/>
          <path d="M69.43 83.33C69.43 37.31 106.73 0 152.74 0h166.63v166.67H152.74c-46.01 0-83.31 37.31-83.31 83.33V83.33Z" fill="url(#__P__microsoft_excel__e)"/>
          <path d="M69.43 83.33C69.43 37.31 106.73 0 152.74 0h166.63v166.67H152.74c-46.01 0-83.31 37.31-83.31 83.33V83.33Z" fill="url(#__P__microsoft_excel__f)"/>
          <path d="M69.43 83.33C69.43 37.31 106.73 0 152.74 0h166.63v166.67H152.74c-46.01 0-83.31 37.31-83.31 83.33V83.33Z" fill="url(#__P__microsoft_excel__g)"/>
          <rect height="166.67" rx="41.66" ry="41.66" fill="url(#__P__microsoft_excel__h)" width="208.29" x="277.71"/>
          <rect height="222.22" rx="45.13" ry="45.13" fill="url(#__P__microsoft_excel__i)" width="222.17" y="236.11"/>
          <rect height="222.22" rx="45.13" ry="45.13" fill-opacity=".3" fill="url(#__P__microsoft_excel__j)" width="222.17" y="236.11"/>
          <path d="M169.48 410.71h-34.25l-21.5-40.47c-.77-1.42-1.36-2.54-1.77-3.37-.35-.88-.74-1.89-1.15-3.01h-.35c-.53 1.42-1.03 2.57-1.5 3.45-.47.89-1.03 1.98-1.68 3.28l-22.3 40.11h-32.3l38.76-63.58-36.1-63.4h33.8l19.11 36.13c.77 1.48 1.42 2.78 1.95 3.9.59 1.06 1.18 2.33 1.77 3.81h.35l1.95-4.07c.53-1 1.24-2.33 2.12-3.98l19.82-35.77h32.21l-36.63 62.43 37.7 64.55Z" fill="#fff"/>
          SVG
        ],
        # Word
        "doc" => [
          'viewBox="0 0 486 500"',
          <<~'SVG'.delete("\n")
          <defs>
          <radialGradient cx="-689.34" cy="753.93" fx="-689.34" fy="753.93" gradientTransform="matrix(47.56 0 0 -20.15 33260.63 15691.18)" gradientUnits="userSpaceOnUse" id="__P__microsoft_word__a" r="13.89">
          <stop offset=".18" stop-color="#1657f4"/>
          <stop offset=".57" stop-color="#0036c4"/>
          </radialGradient>
          <radialGradient cx="-730.97" cy="806.4" fx="-730.97" fy="806.4" gradientTransform="matrix(-20.22495 21.28288 52.40647 49.82267 -56559.12 -24498.36)" gradientUnits="userSpaceOnUse" id="__P__microsoft_word__c" r="13.89">
          <stop offset=".14" stop-color="#d471ff"/>
          <stop offset=".83" stop-color="#509df5" stop-opacity="0"/>
          </radialGradient>
          <radialGradient cx="-682.21" cy="801.86" fx="-682.21" fy="801.86" gradientTransform="matrix(0 18.62 101.62 0 -81063.08 13022.32)" gradientUnits="userSpaceOnUse" id="__P__microsoft_word__d" r="13.89">
          <stop offset=".28" stop-color="#4f006f" stop-opacity="0"/>
          <stop offset="1" stop-color="#4f006f"/>
          </radialGradient>
          <radialGradient cx="-749.58" cy="798.74" fx="-749.58" fy="798.74" gradientTransform="matrix(-28.7167 6.70901 16.06567 68.78884 -33867.69 -49911.37)" gradientUnits="userSpaceOnUse" id="__P__microsoft_word__f" r="13.89">
          <stop offset=".06" stop-color="#e4a7fe"/>
          <stop offset=".54" stop-color="#e4a7fe" stop-opacity="0"/>
          </radialGradient>
          <radialGradient cx="-675.64" cy="797.48" fx="-675.64" fy="797.48" gradientTransform="matrix(15.99196 15.99755 15.99476 -15.99476 -1949 23805.98)" gradientUnits="userSpaceOnUse" id="__P__microsoft_word__g" r="13.89">
          <stop offset=".08" stop-color="#367af2"/>
          <stop offset=".87" stop-color="#001a8f"/>
          </radialGradient>
          <radialGradient cx="-657.62" cy="854.65" fx="-657.62" fy="854.65" gradientTransform="matrix(0 11.2 12.76 0 -10796.09 7734.8)" gradientUnits="userSpaceOnUse" id="__P__microsoft_word__h" r="13.89">
          <stop offset=".59" stop-color="#2763e5" stop-opacity="0"/>
          <stop offset=".97" stop-color="#58aafe"/>
          </radialGradient>
          <linearGradient gradientTransform="matrix(1 0 0 -1 0 502)" gradientUnits="userSpaceOnUse" id="__P__microsoft_word__b" x1="69.43" x2="388.45" y1="238.11" y2="238.11">
          <stop offset="0" stop-color="#66c0ff"/>
          <stop offset=".26" stop-color="#0094f0"/>
          </linearGradient>
          <linearGradient gradientTransform="matrix(1 0 0 -1 0 502)" gradientUnits="userSpaceOnUse" id="__P__microsoft_word__e" x1="69.48" x2="485.94" y1="380.04" y2="373.16">
          <stop offset="0" stop-color="#9deaff"/>
          <stop offset=".2" stop-color="#3bd5ff"/>
          </linearGradient>
          </defs>
          <path d="m69.43 376.25 194.4-237.36L486 293.13v158.26c0 26.85-21.76 48.61-48.6 48.61H152.74c-46.01 0-83.31-37.31-83.31-83.33v-40.42Z" fill="url(#__P__microsoft_word__a)"/>
          <path d="M69.43 208.87c0-34.52 27.98-62.5 62.49-62.5h283.11L486 111.11v173.61c0 26.85-21.76 48.61-48.6 48.61H152.74c-46.01 0-83.31 37.31-83.31 83.33v-207.8Z" fill="url(#__P__microsoft_word__b)"/>
          <path d="M69.43 208.87c0-34.52 27.98-62.5 62.49-62.5h283.11L486 111.11v173.61c0 26.85-21.76 48.61-48.6 48.61H152.74c-46.01 0-83.31 37.31-83.31 83.33v-207.8Z" fill="url(#__P__microsoft_word__c)" fill-opacity=".6"/>
          <path d="M69.43 208.87c0-34.52 27.98-62.5 62.49-62.5h283.11L486 111.11v173.61c0 26.85-21.76 48.61-48.6 48.61H152.74c-46.01 0-83.31 37.31-83.31 83.33v-207.8Z" fill="url(#__P__microsoft_word__d)" fill-opacity=".1"/>
          <path d="M69.43 83.33C69.43 37.31 106.73 0 152.74 0H437.4C464.24 0 486 21.76 486 48.61v69.44c0 26.85-21.76 48.61-48.6 48.61H152.74c-46.01 0-83.31 37.31-83.31 83.33V83.33Z" fill="url(#__P__microsoft_word__e)"/>
          <path d="M69.43 83.33C69.43 37.31 106.73 0 152.74 0H437.4C464.24 0 486 21.76 486 48.61v69.44c0 26.85-21.76 48.61-48.6 48.61H152.74c-46.01 0-83.31 37.31-83.31 83.33V83.33Z" fill="url(#__P__microsoft_word__f)" fill-opacity=".8"/>
          <rect height="222.22" rx="45.13" ry="45.13" fill="url(#__P__microsoft_word__g)" width="222.17" y="236.11"/>
          <rect height="222.22" rx="45.13" ry="45.13" fill="url(#__P__microsoft_word__h)" fill-opacity=".65" width="222.17" y="236.11"/>
          <path d="M187.26 283.73 159.92 410.7l-32.69.02-16.14-76.19-16.9 76.19h-33L34.91 283.75h26.95l16.21 83.79 16.11-83.79h33.04l16.87 83.79 15.82-83.79 27.34-.02Z" fill="#fff"/>
          SVG
        ],
        # PowerPoint
        "ppt" => [
          'viewBox="60 78.75 581.25 562.5"',
          <<~'SVG'.delete("\n")
          <defs>
          <radialGradient cx="0" cy="0" fx="0" fy="0" gradientTransform="rotate(135 185.459 218.557) scale(564.67953 950.43148)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__b" r="1">
          <stop offset=".152" stop-color="#aa1d2d" stop-opacity="1"/>
          <stop offset=".381" stop-color="#d12b18" stop-opacity=".439216"/>
          <stop offset=".602" stop-color="#ff3c00" stop-opacity="0"/>
          </radialGradient>
          <radialGradient cx="0" cy="0" fx="0" fy="0" gradientTransform="matrix(484.01207 -228.61784 414.17447 876.85825 -19.41 588.618)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__c" r="1">
          <stop offset=".407" stop-color="#ff66fb" stop-opacity=".501961"/>
          <stop offset="1" stop-color="#ea3d01" stop-opacity="0"/>
          </radialGradient>
          <radialGradient cx="0" cy="0" fx="0" fy="0" gradientTransform="matrix(355.8576 74.56878 -71.0897 339.25471 312.756 393.631)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__e" r="1">
          <stop offset=".786" stop-color="#ffa05c" stop-opacity="0"/>
          <stop offset=".905" stop-color="#ffce84" stop-opacity="1"/>
          </radialGradient>
          <radialGradient cx="0" cy="0" fx="0" fy="0" gradientTransform="matrix(307.21144 -201.01593 192.23383 293.78981 369.795 355.78)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__f" r="1">
          <stop offset=".295" stop-color="#ff99e9" stop-opacity=".8"/>
          <stop offset=".728" stop-color="#ff99e9" stop-opacity="0"/>
          </radialGradient>
          <radialGradient cx="0" cy="0" fx="0" fy="0" gradientTransform="matrix(257.14316 -294.39511 268.86446 234.84308 328.567 398.718)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__g" r="1">
          <stop offset="0" stop-color="#fd6ef9" stop-opacity="1"/>
          <stop offset=".637" stop-color="#f94" stop-opacity="1"/>
          <stop offset=".852" stop-color="#fcc479" stop-opacity="1"/>
          </radialGradient>
          <radialGradient cx="0" cy="0" fx="0" fy="0" gradientTransform="matrix(-29.04584 196.8193 -444.81484 -65.64406 302.985 115.92)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__h" r="1">
          <stop offset=".144" stop-color="#ff8d13" stop-opacity="1"/>
          <stop offset=".537" stop-color="#ff7f29" stop-opacity="0"/>
          </radialGradient>
          <radialGradient cx="0" cy="0" fx="0" fy="0" gradientTransform="rotate(45 -386.466 244.891) scale(339.41099)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__i" r="1">
          <stop offset="0" stop-color="#f8193e" stop-opacity="1"/>
          <stop offset=".939" stop-color="#920616" stop-opacity="1"/>
          </radialGradient>
          <radialGradient cx="0" cy="0" fx="0" fy="0" gradientTransform="matrix(0 168 -191.25 0 179.97 489)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__j" r="1">
          <stop offset=".576" stop-color="#ffb055" stop-opacity="0"/>
          <stop offset=".974" stop-color="#fff2be" stop-opacity=".301961"/>
          </radialGradient>
          <linearGradient gradientTransform="scale(15)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__a" x1="22.096" x2="-.876" y1="4.056" y2="26.033">
          <stop offset=".058" stop-color="#ff7f48" stop-opacity="1"/>
          <stop offset="1" stop-color="#e5495b" stop-opacity="1"/>
          </linearGradient>
          <linearGradient gradientTransform="scale(15)" gradientUnits="userSpaceOnUse" id="__P__microsoft_powerpoint__d" x1="27.549" x2="47.729" y1="28.172" y2="13.216">
          <stop offset=".311" stop-color="#ff6e30" stop-opacity="1"/>
          <stop offset=".635" stop-color="#ffa05c" stop-opacity="1"/>
          </linearGradient>
          </defs>
          <path d="M641.2 360c0-155.332-125.907-281.25-281.223-281.25C204.66 78.75 78.75 204.668 78.75 360s125.91 281.25 281.227 281.25c155.316 0 281.222-125.918 281.222-281.25Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__a)"/>
          <path d="M641.2 360c0-155.332-125.907-281.25-281.223-281.25C204.66 78.75 78.75 204.668 78.75 360s125.91 281.25 281.227 281.25c155.316 0 281.222-125.918 281.222-281.25Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__b)"/>
          <path d="M641.2 360c0-155.332-125.907-281.25-281.223-281.25C204.66 78.75 78.75 204.668 78.75 360s125.91 281.25 281.227 281.25c155.316 0 281.222-125.918 281.222-281.25Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__c)"/>
          <path d="M360.016 78.75c155.312.004 281.218 125.922 281.218 281.25 0 51.672-13.96 100.07-38.273 141.68l4.57-10.121c27.832-61.797-17.406-131.727-85.183-131.676l-111.93.086c-27.824.023-50.402-22.535-50.402-50.36V197.477c-.004-67.805-70.012-112.993-131.793-85.067l-8.996 4.074c41.406-23.992 89.492-37.734 140.789-37.734Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__d)"/>
          <path d="M360.016 78.75c155.312.004 281.218 125.922 281.218 281.25 0 51.672-13.96 100.07-38.273 141.68l4.57-10.121c27.832-61.797-17.406-131.727-85.183-131.676l-111.93.086c-27.824.023-50.402-22.535-50.402-50.36V197.477c-.004-67.805-70.012-112.993-131.793-85.067l-8.996 4.074c41.406-23.992 89.492-37.734 140.789-37.734Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__e)"/>
          <path d="M360.016 78.75c155.312.004 281.218 125.922 281.218 281.25 0 51.672-13.96 100.07-38.273 141.68l4.57-10.121c27.832-61.797-17.406-131.727-85.183-131.676l-111.93.086c-27.824.023-50.402-22.535-50.402-50.36V197.477c-.004-67.805-70.012-112.993-131.793-85.067l-8.996 4.074c41.406-23.992 89.492-37.734 140.789-37.734Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__f)"/>
          <path d="M360.016 78.75c155.312.004 281.218 125.922 281.218 281.25 0 51.672-13.96 100.07-38.273 141.68l4.57-10.121c27.832-61.797-17.406-131.727-85.183-131.676l-111.93.086c-27.824.023-50.402-22.535-50.402-50.36V197.477c-.004-67.805-70.012-112.993-131.793-85.067l-8.996 4.074c41.406-23.992 89.492-37.734 140.789-37.734Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__g)"/>
          <path d="M360.016 78.75c155.312.004 281.218 125.922 281.218 281.25 0 51.672-13.96 100.07-38.273 141.68l4.57-10.121c27.832-61.797-17.406-131.727-85.183-131.676l-111.93.086c-27.824.023-50.402-22.535-50.402-50.36V197.477c-.004-67.805-70.012-112.993-131.793-85.067l-8.996 4.074c41.406-23.992 89.492-37.734 140.789-37.734Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__h)"/>
          <path d="M108.75 345h142.5c26.926 0 48.75 21.824 48.75 48.75v142.5c0 26.926-21.824 48.75-48.75 48.75h-142.5C81.824 585 60 563.176 60 536.25v-142.5C60 366.824 81.824 345 108.75 345Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__i)"/>
          <path d="M108.75 345h142.5c26.926 0 48.75 21.824 48.75 48.75v142.5c0 26.926-21.824 48.75-48.75 48.75h-142.5C81.824 585 60 563.176 60 536.25v-142.5C60 366.824 81.824 345 108.75 345Zm0 0" stroke="none" fill-rule="nonzero" fill="url(#__P__microsoft_powerpoint__j)"/>
          <path d="M168.293 488.906v44.664h-30.875V396.426h47.7c17.077 0 30.077 3.73 39 11.191 8.987 7.457 13.48 18.52 13.48 33.184 0 15.113-5.036 26.906-15.106 35.387-10.004 8.48-23.453 12.718-40.34 12.718Zm0-68.761v45.043h12.906c7.645 0 13.543-2.004 17.684-6.024 4.14-4.016 6.215-9.785 6.215-17.309 0-6.949-2.043-12.304-6.121-16.07-4.016-3.762-9.782-5.64-17.301-5.64Zm0 0" stroke="none" fill-rule="nonzero" fill="#fff" fill-opacity="1"/>
          SVG
        ],
        # PDF
        "pdf" => [
          'viewBox="0 0 75.32 92.604"',
          <<~'SVG'.delete("\n")
          <path d="M-29.633 123.947c-3.552 0-6.443 2.894-6.443 6.446v49.498c0 3.551 2.891 6.445 6.443 6.445h37.85c3.552 0 6.443-2.893 6.443-6.445v-40.702s.102-1.191-.416-2.351a6.516 6.516 0 0 0-1.275-1.844 1.058 1.058 0 0 0-.006-.008l-9.39-9.21a1.058 1.058 0 0 0-.016-.016s-.802-.764-1.99-1.274c-1.4-.6-2.842-.537-2.842-.537l.021-.002z" fill="#ff2116" transform="translate(53.548 -183.975) scale(1.4843)"/>
          <path d="M-29.633 126.064h28.38a1.058 1.058 0 0 0 .02 0s1.135.011 1.965.368a5.385 5.385 0 0 1 1.373.869l9.368 9.19s.564.595.838 1.208c.22.495.234 1.4.234 1.4a1.058 1.058 0 0 0-.002.046v40.746a4.294 4.294 0 0 1-4.326 4.328h-37.85a4.294 4.294 0 0 1-4.326-4.328v-49.498a4.294 4.294 0 0 1 4.326-4.328z" fill="#f5f5f5" transform="translate(53.548 -183.975) scale(1.4843)"/>
          <path d="M18.804 55.135c-2.162-2.162.177-5.133 6.526-8.288l3.994-1.985 1.557-3.405a134.054 134.054 0 0 0 2.838-6.79l1.283-3.386-.884-2.506c-1.087-3.08-1.474-7.71-.785-9.374.934-2.255 3.994-2.024 5.205.393.946 1.888.849 5.307-.272 9.618l-.92 3.534.81 1.375c.445.756 1.746 2.55 2.89 3.989l2.152 2.676 2.677-.35c8.503-1.11 11.416.777 11.416 3.48 0 3.413-6.677 3.695-12.284-.243-1.262-.886-2.128-1.767-2.128-1.767s-3.513.716-5.243 1.182c-1.785.48-2.675.782-5.29 1.665 0 0-.918 1.332-1.516 2.301-2.224 3.604-4.821 6.59-6.676 7.677-2.077 1.217-4.254 1.3-5.35.204zm3.393-1.212c1.216-.751 3.676-3.66 5.378-6.361l.69-1.093-3.14 1.578c-4.848 2.438-7.066 4.735-5.913 6.125.648.78 1.423.716 2.985-.25zm31.494-8.84c1.189-.833 1.016-2.51-.328-3.187-1.045-.527-1.888-.635-4.606-.595-1.67.114-4.354.45-4.81.553 0 0 1.476 1.02 2.13 1.394.872.498 2.99 1.422 4.537 1.895 1.526.467 2.409.418 3.077-.06zm-12.663-5.264c-.72-.756-1.943-2.334-2.719-3.507-1.014-1.33-1.523-2.27-1.523-2.27s-.741 2.386-1.35 3.82l-1.898 4.692-.55 1.065s2.925-.96 4.414-1.348c1.576-.412 4.776-1.041 4.776-1.041zm-4.081-16.365c.184-1.54.261-3.078-.233-3.853-1.373-1.5-3.03-.25-2.749 3.318.095 1.2.393 3.25.791 4.515l.725 2.299.51-1.732c.28-.952.71-2.998.956-4.547z" fill="#ff2116"/>
          <path d="M-20.93 167.839h2.365q1.133 0 1.84.217.706.21 1.19.944.482.728.482 1.756 0 .945-.392 1.624-.392.678-1.056.98-.658.3-2.03.3h-.818v3.73h-1.581zm1.58 1.224v3.33h.785q1.05 0 1.448-.391.406-.392.406-1.274 0-.657-.266-1.063-.266-.413-.588-.504-.315-.098-1-.098zm5.508-1.224h2.148q1.56 0 2.49.552.938.553 1.414 1.645.483 1.091.483 2.42 0 1.4-.434 2.499-.427 1.091-1.316 1.763-.881.672-2.518.672h-2.267zm1.58 1.266v7.018h.659q1.378 0 2-.952.623-.958.623-2.553 0-3.513-2.623-3.513zm6.473-1.266h5.304v1.266h-3.723v2.855h2.981v1.266h-2.98v4.164H-5.79z" fill="#2c2c2c" transform="translate(53.548 -183.975) scale(1.4843)"/>
          SVG
        ],
        # Markdown
        "md" => [
          'fill="none" viewBox="0 0 208 128"',
          <<~'SVG'.delete("\n")
          <g fill="#000">
          <path clip-rule="evenodd" d="M15 10a5 5 0 0 0-5 5v98a5 5 0 0 0 5 5h178a5 5 0 0 0 5-5V15a5 5 0 0 0-5-5zM0 15A15 15 0 0 1 15 0h178a15 15 0 0 1 15 15v98a15 15 0 0 1-15 15H15a15 15 0 0 1-15-15z" fill-rule="evenodd"/>
          <path d="M30 98V30h20l20 25 20-25h20v68H90V59L70 84 50 59v39zm125 0-30-33h20V30h20v35h20z"/>
          </g>
          SVG
        ],
        # JSON Schema
        "json" => [
          'preserveAspectRatio="xMidYMid" viewBox="0 0 256 220"',
          <<~'SVG'.delete("\n")
          <path d="M70.206 0v16.767c-6.616 0-11.833 1.032-15.622 3.082-3.788 2.05-6.475 5.23-8.043 9.543-1.57 4.312-2.361 9.811-2.361 16.484v34.24c0 4.454-.58 8.511-1.754 12.159-1.173 3.647-3.322 6.786-6.46 9.415-3.153 2.63-7.606 4.652-13.403 6.08-.735.17-1.569.31-2.36.466v2.644l1.597.298c.262.052.518.107.763.168 5.797 1.428 10.264 3.45 13.403 6.08 3.138 2.629 5.287 5.767 6.46 9.415 1.174 3.661 1.754 7.705 1.754 12.158v34.24c0 6.688.791 12.159 2.36 16.442 1.57 4.284 4.256 7.465 8.044 9.543 3.79 2.078 9.006 3.125 15.622 3.125v16.78c-8.397 0-15.438-.918-21.15-2.742-5.71-1.824-10.263-4.623-13.698-8.383-3.436-3.761-5.896-8.525-7.408-14.293-1.513-5.768-2.262-12.583-2.262-20.457V145.87c0-9.36-1.909-16.032-5.698-20.033-3.803-4.001-10.461-5.994-19.99-5.994V99.3c9.529 0 16.201-1.993 19.99-5.994 3.803-4.001 5.698-10.674 5.698-20.033V45.876c0-7.875.749-14.689 2.262-20.457 1.512-5.768 3.972-10.532 7.408-14.293 3.435-3.76 7.987-6.56 13.699-8.383C54.768.919 61.823 0 70.207 0Zm115.588 0c8.383 0 15.438.919 21.149 2.743 5.712 1.823 10.264 4.623 13.7 8.383 3.42 3.76 5.895 8.525 7.407 14.293 1.513 5.768 2.262 12.582 2.262 20.457v27.398c0 9.36 1.895 16.032 5.698 20.033 3.788 4 10.461 5.994 19.99 5.994v20.528c-9.529 0-16.188 1.993-19.99 5.994-3.79 4-5.698 10.674-5.698 20.033v27.384c0 7.874-.749 14.689-2.262 20.457-1.512 5.768-3.972 10.532-7.408 14.292-3.421 3.761-7.987 6.56-13.7 8.384-5.71 1.824-12.751 2.743-21.148 2.743v-16.781c6.616 0 11.833-1.047 15.622-3.125 3.788-2.078 6.474-5.259 8.043-9.542 1.57-4.284 2.361-9.756 2.361-16.443v-34.24c0-4.453.58-8.497 1.754-12.158 1.173-3.648 3.322-6.786 6.46-9.416 3.139-2.63 7.606-4.651 13.403-6.079.735-.184 1.569-.311 2.36-.467v-2.643l-1.597-.305a25.155 25.155 0 0 1-.763-.162c-5.797-1.413-10.25-3.435-13.403-6.065-3.138-2.63-5.287-5.768-6.46-9.415-1.174-3.648-1.754-7.705-1.754-12.158V45.876c0-6.673-.791-12.172-2.36-16.484-1.57-4.312-4.256-7.493-8.044-9.543-3.79-2.05-9.006-3.082-15.622-3.082V0Zm15.876 109.282c0 .976-1.866 3.436-4.128 5.472-3.79 3.404-9.334 8.707-14.568 13.853l-3.835 3.798-5.112 5.165c-3.334 3.42-5.58 5.86-5.58 6.165 0 .537 3.987 7.422 8.879 15.31l8.256 13.347a1.553 1.553 0 0 1-.17 1.866l-1.965 1.513c-1.484 1.64-2.488 2.926-2.686 4.538.257.72-.458 1.17-1.384 1.601l-1.09.49c-3.145 1.463-5.531-.075-14.063-9.928l-4.027-4.685c-4.036-4.63-7.444-8.149-7.95-8.162-1.287-.028-15.524 15.537-26.537 29.01-9.712 11.876-18.265 12.116-20.74 9.784-4.17-3.959-3.562-10.73 1.57-17.375l.667-.83c2.516-3.034 7.902-8.708 14.032-14.867l2.047-2.047 3.66-3.615a506.785 506.785 0 0 1 10.753-10.252l4.637-4.27-9.461-20.315c-5.715-12.502-5.226-13.604 3.048-14.605l7.728-.862 6.715 10.15c3.69 5.585 7.252 10.152 7.889 10.152.592 0 6.38-4.608 13.188-10.48l6.375-5.528c7.693-6.598 9.283-7.392 12.387-7.087l.89.107c2.424.337 4.598.175 5.368-.366l.175-.157c1.3-1.555 5.032.75 5.032 3.11Zm-38.454-92.897c6.164 0 7.083 2.15 7.083 2.15-20.938 10.927-38.652 30.409-56.946 66.29l-2.946 5.873-11.375 22.119c-.897 1.63-1.075-.646-5.084-6.115l-.684-.912C71.892 73.885 56.314 67.89 56.407 67.383c8.257-5.32 23.724-.117 33.28 8.38l.354.339.946.825c1.558 1.399 2.289 2.302 4.61 4.886.232 0 2.678-3.861 5.22-7.975l5.92-9.71c21.291-33.577 43.557-47.771 56.479-47.743Z" fill="#002CC4"/>
          SVG
        ],
        # CSS
        "css" => [
          'viewBox="0 0 512 512"',
          <<~'SVG'.delete("\n")
          <path d="M71.357 460.819 30.272 0h451.456l-41.129 460.746L255.724 512z" fill="#264de4"/>
          <path d="m405.388 431.408 35.148-393.73H256v435.146z" fill="#2965f1"/>
          <path d="m124.46 208.59 5.065 56.517H256V208.59zm-5.041-57.875H256V94.197H114.281zM256 355.372l-.248.066-62.944-16.996-4.023-45.076h-56.736l7.919 88.741 115.772 32.14.26-.073z" fill="#ebebeb"/>
          <path d="M255.805 208.59v56.517H325.4l-6.56 73.299-63.035 17.013v58.8l115.864-32.112.85-9.549 13.28-148.792 1.38-15.176 10.203-114.393H255.805v56.518h79.639L330.3 208.59z" fill="#fff"/>
          SVG
        ],
        # HTML5
        "html" => [
          'viewBox="0 0 452 520"',
          <<~'SVG'.delete("\n")
          <path d="M41 460L0 0h451l-41 460-185 52" fill="#e34f26"/>
          <path d="M226 472l149-41 35-394H226" fill="#ef652a"/>
          <path d="M226 208h-75l-5-58h80V94H84l15 171h127zm0 147l-64-17-4-45h-56l7 89 117 32z" fill="#ecedee"/>
          <path d="M226 265h69l-7 73-62 17v59l115-32 16-174H226zm0-171v56h136l5-56z" fill="#fff"/>
          SVG
        ]
      }.freeze

      module_function

      # The kind of glyph a file takes, from its name and content type,
      # as the original sorts them.
      #
      # @param name [String] the file's name
      # @param content_type [String, nil] its MIME type
      # @return [String] one of KINDS
      def kind_for(name, content_type)
        extension = name.to_s.split(".").last.to_s.downcase
        type = content_type.to_s
        return "html" if %w[htm html].include?(extension)
        return "css" if extension == "css"
        return "pdf" if type == "application/pdf" || extension == "pdf"
        return "doc" if type.include?("wordprocessingml") || type == "application/msword" || %w[doc docx].include?(extension)
        return "sheet" if type.include?("spreadsheet") || type.include?("excel") || type == "text/csv" || %w[xls xlsx csv ods].include?(extension)
        return "txt" if type == "text/plain" || extension == "txt"
        return "json" if type.include?("json") || extension == "json"
        return "md" if %w[md mdx].include?(extension) || type.include?("markdown")
        return "ppt" if type.include?("presentation") || type.include?("powerpoint") || %w[ppt pptx].include?(extension)

        "file"
      end

      # Whether a kind has a brand glyph here (txt and file do not).
      #
      # @param kind [String]
      # @return [Boolean]
      def brand?(kind) = MARKUP.key?(kind)

      # A brand glyph's svg, hidden from assistive technology, its
      # gradient ids prefixed so that two on a page never share one.
      #
      # @param kind [String] a kind with a brand glyph
      # @param prefix [String] the ids' prefix, unique on the page
      # @param css_class [String] the svg's class
      # @return [ActiveSupport::SafeBuffer]
      def svg(kind, prefix:, css_class:)
        attributes, markup = MARKUP.fetch(kind)
        ids = "#{ERB::Util.html_escape(prefix)}-"
        # The markup is this file's own, with no text from outside but the escaped prefix and class.
        %(<svg #{attributes} class="#{ERB::Util.html_escape(css_class)}" aria-hidden="true" focusable="false">#{markup.gsub("__P__", ids)}</svg>).html_safe # rubocop:disable Rails/OutputSafety
      end
    end
  end
end
