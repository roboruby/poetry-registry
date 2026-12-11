# frozen_string_literal: true

module Community
  module CultUiSvgBands
    # The 22 named bands as data, and the two path builders. Each entry is the
    # original's title and viewBox, the extra classes its SVG wears (the
    # ornament scale below the md breakpoint, a bottom origin), and its
    # drawing: a list of [tag, attributes] pairs (a group holds a third item,
    # its children), or the name of the builder that computes it. Every
    # element strokes in currentColor unless its attributes set stroke:.
    # Numbers print as JavaScript prints them (1300, not 1300.0).
    module Shapes
      CASTLE_WALL = { bottom_y: 179, top_y: 46, crene_y: 106, x_min: 1, x_max: 2399 }.freeze
      ZIGZAG = { x_min: 1, x_max: 2399, bottom_y: 199, peak_y: 2, valley_y: 100 }.freeze

      TABLE = {
        flat_single_angle_band: {
          title: "Flat top band with single right-side angle", view_box: "0 0 2400 200",
          draw: [ [ :path, { d: "M1 199V6C1 3 3 1 6 1H1792C1796 1 1800 2 1802 5L2395 193C2397 196 2398 198 2399 199H1Z" } ] ]
        },
        castle_wall_band: {
          title: "Castle wall battlement band", view_box: "0 0 2400 180",
          draw: :castle_wall
        },
        symmetric_v_band: {
          title: "Symmetric V-profile top band", view_box: "0 0 2400 300",
          draw: [ [ :path, { d: "M1 299H2399V15C2399 9 2394 4 2388 4L2006 246C2003 249 1998 250 1993 250H407C402 250 397 249 394 246L12 4C6 4 1 9 1 15V299Z" } ] ]
        },
        notched_top_band: {
          title: "Top band with twin notches", view_box: "0 0 2400 250",
          draw: [ [ :path, { d: "M1 249V31H600C602 31 604 32 605 34L636 77C637 79 639 80 641 80H659C661 80 663 79 664 77L695 34C696 32 698 31 700 31H1700C1702 31 1704 32 1705 34L1736 77C1737 79 1739 80 1741 80H1759C1761 80 1763 79 1764 77L1795 34C1796 32 1798 31 1800 31H2399V249H1Z" } ] ]
        },
        zigzag_sawtooth_band: {
          title: "Zigzag sawtooth section band", view_box: "0 0 2400 200",
          draw: :zigzag
        },
        center_tab_band: {
          title: "Band band with centered top tab", view_box: "0 0 2400 200",
          draw: [ [ :path, { d: "M1 199V80H1044C1044 80 1044 76 1048 76V6C1048 2 1052 2 1056 2H1344C1348 2 1352 2 1352 6V76C1352 80 1356 80 1360 80H2399V199H1Z" } ] ]
        },
        diagonal_slash_band: {
          title: "Diagonal slash parallelogram band", view_box: "0 0 2400 250",
          draw: [ [ :path, { d: "M1 249L394 8C397 4 400 2 404 2H2399V249H1Z" } ] ]
        },
        arrow_chevron_band: {
          title: "Right-pointing arrow chevron band", view_box: "0 0 2400 300",
          draw: [ [ :path, { d: "M1 298V2H2094C2098 2 2102 3 2105 6L2399 144C2399 148 2399 152 2399 156L2105 294C2102 297 2098 298 2094 298H1Z" } ] ]
        },
        staircase_band: {
          title: "Descending staircase section band", view_box: "0 0 2400 350",
          draw: [ [ :path, { d: "M1 349V2H474C478 2 480 4 480 8V56C480 60 482 62 486 62H954C958 62 960 64 960 68V116C960 120 962 122 966 122H1434C1438 122 1440 124 1440 128V176C1440 180 1442 182 1446 182H1914C1918 182 1920 184 1920 188V236C1920 240 1922 242 1926 242H2399V349H1Z" } ] ]
        },
        stepped_left_steep_right_band: {
          title: "Left stepped edge with steep right angle band", view_box: "0 0 2400 400",
          draw: [ [ :path, { d: "M1 399V255C1 251 4 248 9 247H71C76 247 80 243 80 238V2H2145C2150 2 2155 4 2158 9L2399 200V399H1Z" } ] ]
        },
        stepped_inset_frame: {
          title: "Inset stepped rectangular frame panel", view_box: "0 0 2400 1000",
          draw: [ [ :path, { d: "M1 1H2399V300H2350V700H2399V999H1V700H50V300H1Z" } ] ]
        },
        angled_corner_panel: {
          title: "Panel with chamfered corners", view_box: "0 0 2400 800",
          draw: [ [ :path, { d: "M1 84C1 81 3 78 6 76L76 6C78 3 81 1 84 1H2316C2319 1 2322 3 2324 6L2394 76C2397 78 2399 81 2399 84V716C2399 719 2397 722 2394 724L2324 794C2322 797 2319 799 2316 799H84C81 799 78 797 76 794L6 724C3 722 1 719 1 716V84Z" } ] ]
        },
        dual_side_notch_frame: {
          title: "Ornamental frame with dual side notches", view_box: "0 0 2402 1372", extra: "origin-top-right max-md:translate-x-3 max-md:scale-x-250 max-md:scale-y-125",
          draw: [ [ :path, { d: "M1.6015 1033.34L4.26185 1343.72C4.39367 1359.1 16.9052 1371.49 32.2849 1371.48L2310.36 1369.51C2317.81 1369.5 2324.95 1366.53 2330.2 1361.25L2393.36 1297.69C2398.57 1292.44 2401.5 1285.35 2401.5 1277.95V1042.9C2401.5 1036.19 2399.09 1029.7 2394.71 1024.62L2364.79 989.877C2360.41 984.795 2358 978.311 2358 971.603V377.809C2358 370.258 2361.05 363.028 2366.46 357.758L2389.04 335.742C2394.45 330.472 2397.5 323.242 2397.5 315.691V29C2397.5 13.536 2384.96 1 2369.5 1H2300.5H1544.71C1536.92 1 1529.49 4.24189 1524.19 9.94736L1501.81 34.0526C1496.51 39.7581 1489.08 43 1481.29 43H926.196C918.712 43 911.539 40.0038 906.279 34.6801L881.221 9.31992C875.961 3.99621 868.788 1 861.304 1H87.598C80.1719 1 73.05 3.95 67.799 9.20102L9.20101 67.799C3.94999 73.05 1 80.1719 1 87.598V315.075C1 322.101 3.64086 328.869 8.3986 334.038L34.1014 361.962C38.8591 367.131 41.5 373.899 41.5 380.925V970.299C41.5 977.786 38.5014 984.961 33.1741 990.222L9.9264 1013.18C4.53979 1018.5 1.53662 1025.77 1.6015 1033.34Z" } ] ]
        },
        top_band_steep_right: {
          title: "Band top band, steep slope on the right", view_box: "0 0 2400 350",
          draw: [ [ :path, { d: "M1 351.897L73.4616 269.083C77.9667 264.549 84.094 262 90.4852 262H2119.12C2131.85 262 2144.06 256.943 2153.06 247.941L2399 2V351.897H1Z" } ] ]
        },
        top_band_steep_both: {
          title: "Band top band, steep on both sides", view_box: "0 0 2400 350",
          draw: [ [ :path, { d: "M1 351.897V2L246.94 247.941C255.94 256.943 268.15 262 280.88 262H2119.12C2131.85 262 2144.06 256.943 2153.06 247.941L2399 2V351.897H1Z" } ] ]
        },
        top_band_steep_left: {
          title: "Band top band, steep slope on the left", view_box: "0 0 2400 350",
          draw: [ [ :g, { transform: "translate(2400 0) scale(-1 1)" }, [ [ :path, { d: "M1 351.897L73.4616 269.083C77.9667 264.549 84.094 262 90.4852 262H2119.12C2131.85 262 2144.06 256.943 2153.06 247.941L2399 2V351.897H1Z" } ] ] ] ]
        },
        bottom_band_steep_right: {
          title: "Band bottom band, mirrored steep-right top geometry", view_box: "0 0 2400 350", extra: "origin-bottom -scale-y-100",
          draw: [ [ :path, { d: "M1 351.897L73.4616 269.083C77.9667 264.549 84.094 262 90.4852 262H2119.12C2131.85 262 2144.06 256.943 2153.06 247.941L2399 2V351.897H1Z" } ] ]
        },
        wavy_bottom_edge: {
          title: "Band bottom, undulating wave trim", view_box: "0 0 2400 172", extra: "origin-top-right max-md:translate-x-3 max-md:scale-x-250 max-md:scale-y-125",
          draw: [ [ :path, { d: "M1.6015 169.87L1.6015 111.42C200.534 111.42 400.267 24.2919 600.801 24.2919C801.335 24.2919 1000.53 111.42 1200 111.42C1399.47 111.42 1598.67 24.2919 1799.2 24.2919C1999.73 24.2919 2199.47 111.42 2398.4 111.42L2398.4 169.87L1.6015 169.87Z" } ] ]
        },
        center_tab_top_band: {
          title: "Band top, single centered tab band", view_box: "0 0 2402 436", extra: "origin-top-right max-md:translate-x-3 max-md:scale-x-250 max-md:scale-y-125",
          draw: [ [ :path, { d: "M1.6015 433.34L1.6015 98.598C1.6015 86.9052 11.1376 77.48 23.2849 77.48H1048.12C1058.72 77.48 1068.96 72.9463 1075.46 64.1826C1102.08 28.2919 1150.44 10.1826 1200 10.1826C1249.56 10.1826 1297.92 28.2919 1324.54 64.1826C1331.04 72.9463 1341.28 77.48 1351.88 77.48H2378.72C2390.86 77.48 2400.4 86.9052 2400.4 98.598V433.34H1.6015Z" } ] ]
        },
        tall_angled_hero_panel: {
          title: "Tall angled hero backdrop panel", view_box: "0 0 2400 1653",
          draw: [ [ :path, { d: "M6.81602 605.752L38.684 642.748C42.4362 647.104 44.5 652.662 44.5 658.411V1628.23C44.5 1641.59 55.4076 1652.38 68.7652 1652.23L2375.26 1626.76C2388.42 1626.62 2399 1615.92 2399 1602.76V2L2153.06 247.941C2144.06 256.943 2131.85 262 2119.12 262H90.4852C84.094 262 77.9667 264.549 73.4616 269.083L7.97632 334.98C3.50795 339.476 1 345.558 1 351.897V590.089C1 595.838 3.06383 601.396 6.81602 605.752Z" } ] ]
        },
        pyramid_step_band: {
          title: "Band band, symmetric pyramid stair steps", view_box: "0 0 2400 320",
          draw: [ [ :path, { class: "fill-background/35", d: "M0 300L0 240L80 240L80 180L160 180L160 120L240 120L240 60L320 60L2080 60L2160 60L2160 120L2240 120L2240 180L2320 180L2320 240L2400 240L2400 300Z", stroke: "none" } ],
            [ :path, { d: "M2400 300L2400 240L2320 240L2320 180L2240 180L2240 120L2160 120L2160 60L2080 60L320 60L240 60L240 120L160 120L160 180L80 180L80 240L0 240L0 300", fill: "none" } ] ]
        },
        pyramid_step_band_lots_of_steps: {
          title: "Band band, twelve symmetric pyramid stair steps", view_box: "0 0 2400 320",
          draw: [ [ :path, { class: "fill-background/35", d: "M0 300L0 280L26.667 280L26.667 260L53.333 260L53.333 240L80 240L80 220L106.667 220L106.667 200L133.333 200L133.333 180L160 180L160 160L186.667 160L186.667 140L213.333 140L213.333 120L240 120L240 100L266.667 100L266.667 80L293.333 80L293.333 60L320 60L2080 60L2106.667 60L2106.667 80L2133.333 80L2133.333 100L2160 100L2160 120L2186.667 120L2186.667 140L2213.333 140L2213.333 160L2240 160L2240 180L2266.667 180L2266.667 200L2293.333 200L2293.333 220L2320 220L2320 240L2346.667 240L2346.667 260L2373.333 260L2373.333 280L2400 280L2400 300Z", stroke: "none" } ],
            [ :path, { d: "M2400 300L2400 280L2373.333 280L2373.333 260L2346.667 260L2346.667 240L2320 240L2320 220L2293.333 220L2293.333 200L2266.667 200L2266.667 180L2240 180L2240 160L2213.333 160L2213.333 140L2186.667 140L2186.667 120L2160 120L2160 100L2133.333 100L2133.333 80L2106.667 80L2106.667 60L2080 60L320 60L293.333 60L293.333 80L266.667 80L266.667 100L240 100L240 120L213.333 120L213.333 140L186.667 140L186.667 160L160 160L160 180L133.333 180L133.333 200L106.667 200L106.667 220L80 220L80 240L53.333 240L53.333 260L26.667 260L26.667 280L0 280L0 300", fill: "none" } ] ]
        }

      }.freeze

      module_function

      # The path of an even battlement: teeth merlons and as many crenes,
      # equal in x, across x 1 to 2399.
      def castle_wall_band_path(teeth)
        raise RangeError, "castle_wall_band_path: teeth must be >= 1" if teeth < 1

        c = CASTLE_WALL
        span = c[:x_max] - c[:x_min]
        parts = [ "M#{c[:x_min]} #{c[:bottom_y]}H#{c[:x_max]}V#{c[:top_y]}" ]
        teeth.times do |i|
          merlon_end = c[:x_max] - ((2 * i + 1) * span) / (2.0 * teeth)
          crene_end = c[:x_max] - ((2 * i + 2) * span) / (2.0 * teeth)
          parts.push("H#{path_x(merlon_end)}", "V#{c[:crene_y]}", "H#{path_x(crene_end)}", "V#{c[:top_y]}")
        end
        parts.push("V#{c[:bottom_y]}Z")
        parts.join
      end

      # The path of a sawtooth top over a flat bottom: teeth peaks, a period of
      # 2400 / teeth, each peak and valley rounded to a whole unit.
      def zigzag_sawtooth_band_path(teeth)
        raise RangeError, "zigzag_sawtooth_band_path: teeth must be >= 2" if teeth < 2

        z = ZIGZAG
        period = 2400.0 / teeth
        parts = [ "M#{z[:x_min]} #{z[:bottom_y]}", "V#{z[:valley_y]}" ]
        (teeth - 1).times do |i|
          parts.push("L#{js_round((i + 0.5) * period)} #{z[:peak_y]}", "L#{js_round((i + 1) * period)} #{z[:valley_y]}")
        end
        parts.push("L#{js_round((teeth - 0.5) * period)} #{z[:peak_y]}", "L#{z[:x_max]} #{z[:valley_y]}",
                   "V#{z[:bottom_y]}", "H#{z[:x_min]}", "Z")
        parts.join
      end

      # The elements of a named band as [tag, attributes] pairs (a group's
      # third item holds its children), numbers printed as strings. teeth: sets
      # the zigzag's count.
      def drawing(name, teeth: 12)
        draw = TABLE.fetch(name)[:draw]
        elements = case draw
        when :castle_wall then [ [ :path, { d: castle_wall_band_path(12) } ] ]
        when :zigzag then [ [ :path, { d: zigzag_sawtooth_band_path(teeth) } ] ]
        else draw
        end
        elements.map { |element| stroked(element) }
      end

      def stroked(element)
        tag, attributes, children = element
        attributes = tag == :g ? attributes : { stroke: "currentColor" }.merge(attributes)
        [ tag, attributes, children&.map { |child| stroked(child) } ]
      end

      # JavaScript's Math.round: halves go up.
      def js_round(value) = (value + 0.5).floor

      # The original's fmtPathX: three decimals, a whole value bare.
      def path_x(value)
        rounded = js_round(value * 1000) / 1000.0
        rounded == rounded.truncate ? rounded.truncate.to_s : format("%.3f", rounded)
      end
    end
  end
end
