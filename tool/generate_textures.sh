#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# chest source textures
dart run tool/generate_chest_textures.dart --sheet=normal.png --size=single --out-top=chest_top.png --out-front=chest_front.png
dart run tool/generate_chest_textures.dart --sheet=ender.png --size=single --out-top=ender_chest_top.png --out-front=ender_chest_front.png
dart run tool/generate_chest_textures.dart --sheet=christmas.png --size=single --out-top=christmas_chest_top.png --out-front=christmas_chest_front.png
dart run tool/generate_chest_textures.dart --sheet=normal_left.png --size=large --side=left --out-top=large_chest_left_top.png --out-front=large_chest_right_front.png
dart run tool/generate_chest_textures.dart --sheet=normal_right.png --size=large --side=right --out-top=large_chest_right_top.png --out-front=large_chest_left_front.png
dart run tool/generate_chest_textures.dart --sheet=christmas_left.png --size=large --side=left --out-top=large_christmas_chest_left_top.png --out-front=large_christmas_chest_right_front.png
dart run tool/generate_chest_textures.dart --sheet=christmas_right.png --size=large --side=right --out-top=large_christmas_chest_right_top.png --out-front=large_christmas_chest_left_front.png

# non-blocks
dart run tool/generate_object_texture.dart --top=cobweb.png --out=cobweb.png --outline=outside
dart run tool/generate_object_texture.dart --top=torch.png --out=torch.png --outline=outside
dart run tool/generate_object_texture.dart --top=dandelion.png --out=dandelion.png --outline=outside
dart run tool/generate_object_texture.dart --top=poppy.png --out=poppy.png --outline=outside
dart run tool/generate_object_texture.dart --top=pink_tulip.png --out=pink_tulip.png --outline=outside
dart run tool/generate_object_texture.dart --top=lily_of_the_valley.png --out=lily_of_the_valley.png --outline=outside
dart run tool/generate_object_texture.dart --top=cornflower.png --out=cornflower.png --outline=outside
dart run tool/generate_object_texture.dart --top=blue_orchid.png --out=blue_orchid.png --outline=outside
dart run tool/generate_object_texture.dart --top=allium.png --out=allium.png --outline=outside
dart run tool/generate_object_texture.dart --top=azure_bluet.png --out=azure_bluet.png --outline=outside
dart run tool/generate_object_texture.dart --top=orange_tulip.png --out=orange_tulip.png --outline=outside
dart run tool/generate_object_texture.dart --top=white_tulip.png --out=white_tulip.png --outline=outside
dart run tool/generate_object_texture.dart --top=red_tulip.png --out=red_tulip.png --outline=outside
dart run tool/generate_object_texture.dart --top=oxeye_daisy.png --out=oxeye_daisy.png --outline=outside
dart run tool/generate_object_texture.dart --top=brown_mushroom.png --out=brown_mushroom.png --outline=outside
dart run tool/generate_object_texture.dart --top=red_mushroom.png --out=red_mushroom.png --outline=outside

# rails
dart run tool/generate_object_texture.dart --top=rail.png --scale=4 --out=rail_north_south.png --outline=outside
dart run tool/generate_object_texture.dart --top=rail.png --scale=4 --rotations=1 --out=rail_east_west.png --outline=outside
dart run tool/generate_object_texture.dart --top=rail_corner.png --scale=4 --out=rail_south_east.png --outline=outside
dart run tool/generate_object_texture.dart --top=rail_corner.png --scale=4 --rotations=1 --out=rail_south_west.png --outline=outside
dart run tool/generate_object_texture.dart --top=rail_corner.png --scale=4 --rotations=2 --out=rail_north_west.png --outline=outside
dart run tool/generate_object_texture.dart --top=rail_corner.png --scale=4 --rotations=3 --out=rail_north_east.png --outline=outside

# blocks
dart run tool/generate_object_texture.dart --top=barrel_top.png --front=barrel_side.png --out=barrel.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=cactus_top.png --front=cactus_side.png --out=cactus.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=cake_top.png --front=cake_side.png --out=cake.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=chiseled_bookshelf_top.png --front=chiseled_bookshelf_occupied.png --out=bookshelf.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=chiseled_bookshelf_top.png --front=chiseled_bookshelf_empty.png --out=bookshelf_empty.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=crafting_table_top.png --front=crafting_table_front.png --out=crafting_table.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=furnace_top.png --front=furnace_front.png --out=furnace.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=furnace_top.png --front=furnace_front_on.png --out=furnace_on.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=glowstone.png --front=glowstone.png --out=glowstone.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=piston_top.png --front=piston_side.png --out=piston.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=piston_top_sticky.png --front=piston_side.png --out=sticky_piston.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=redstone_block.png --front=redstone_block.png --out=redstone_block.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=redstone_lamp.png --front=redstone_lamp.png --out=redstone_lamp.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=redstone_lamp_on.png --front=redstone_lamp_on.png --out=redstone_lamp_on.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=tnt_top.png --front=tnt_side.png --out=tnt.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=gold_block.png --front=gold_block.png --out=gold_block.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=sea_lantern.png --front=sea_lantern.png --out=sea_lantern.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=melon_top.png --front=melon_side.png --out=melon.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=pumpkin_top.png --front=pumpkin_side.png --out=pumpkin.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=pumpkin_top.png --front=carved_pumpkin.png --out=carved_pumpkin.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=pumpkin_top.png --front=jack_o_lantern.png --out=jack_o_lantern.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=end_portal_frame_top.png --front=end_portal_frame_side.png --out=end_portal_frame.png --skip-bottom-outline
# end_portal_frame_eye.png is composed manually

# ores
dart run tool/generate_object_texture.dart --top=coal_ore.png --front=coal_ore.png --out=coal_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=copper_ore.png --front=copper_ore.png --out=copper_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=iron_ore.png --front=iron_ore.png --out=iron_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=gold_ore.png --front=gold_ore.png --out=gold_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=lapis_ore.png --front=lapis_ore.png --out=lapis_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=redstone_ore.png --front=redstone_ore.png --out=redstone_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=diamond_ore.png --front=diamond_ore.png --out=diamond_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=emerald_ore.png --front=emerald_ore.png --out=emerald_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=deepslate_coal_ore.png --front=deepslate_coal_ore.png --out=deepslate_coal_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=deepslate_copper_ore.png --front=deepslate_copper_ore.png --out=deepslate_copper_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=deepslate_iron_ore.png --front=deepslate_iron_ore.png --out=deepslate_iron_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=deepslate_gold_ore.png --front=deepslate_gold_ore.png --out=deepslate_gold_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=deepslate_lapis_ore.png --front=deepslate_lapis_ore.png --out=deepslate_lapis_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=deepslate_redstone_ore.png --front=deepslate_redstone_ore.png --out=deepslate_redstone_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=deepslate_diamond_ore.png --front=deepslate_diamond_ore.png --out=deepslate_diamond_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=deepslate_emerald_ore.png --front=deepslate_emerald_ore.png --out=deepslate_emerald_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=nether_gold_ore.png --front=nether_gold_ore.png --out=nether_gold_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=nether_quartz_ore.png --front=nether_quartz_ore.png --out=nether_quartz_ore.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=ancient_debris_top.png --front=ancient_debris_side.png --out=ancient_debris.png --skip-bottom-outline

# chests
dart run tool/generate_object_texture.dart --top=chest_top.png --front=chest_front.png --out=chest.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=ender_chest_top.png --front=ender_chest_front.png --out=ender_chest.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=christmas_chest_top.png --front=christmas_chest_front.png --out=christmas_chest.png --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=large_chest_left_top.png --front=large_chest_left_front.png --out=large_chest_left.png --halign=right --skip-right-outline --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=large_chest_right_top.png --front=large_chest_right_front.png --out=large_chest_right.png --halign=left --skip-left-outline --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=large_christmas_chest_left_top.png --front=large_christmas_chest_left_front.png --out=large_christmas_chest_left.png --halign=right --skip-right-outline --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=large_christmas_chest_right_top.png --front=large_christmas_chest_right_front.png --out=large_christmas_chest_right.png --halign=left --skip-left-outline --skip-bottom-outline

# bed (east and west are reversed in the source textures vs. in this game)
dart run tool/generate_object_texture.dart --top=red_bed_head_up.png --front=red_bed_head_east.png --out=red_bed_head_west.png --rotations=1 --valign=bottom --halign=left --outline=outside --skip-bottom-outline --skip-left-outline
dart run tool/generate_object_texture.dart --top=red_bed_foot_up.png --front=red_bed_foot_east.png --out=red_bed_foot_west.png --rotations=1 --valign=bottom --halign=right --outline=outside --skip-right-outline --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=red_bed_head_up.png --front=red_bed_head_west.png --out=red_bed_head_east.png --rotations=3 --valign=bottom --halign=right --outline=outside --skip-bottom-outline --skip-right-outline
dart run tool/generate_object_texture.dart --top=red_bed_foot_up.png --front=red_bed_foot_west.png --out=red_bed_foot_east.png --rotations=3 --valign=bottom --halign=left --outline=outside --skip-left-outline --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=red_bed_head_up.png --out=red_bed_head_south.png --valign=bottom --outline=outside --skip-bottom-outline
dart run tool/generate_object_texture.dart --top=red_bed_foot_up.png --front=red_bed_foot_south.png --out=red_bed_foot_south.png --valign=top --outline=outside --skip-bottom-outline --skip-top-outline
dart run tool/generate_object_texture.dart --top=red_bed_head_up.png --front=bed_head_north.png --out=red_bed_head_north.png --rotations=2 --valign=top --outline=outside --skip-bottom-outline --skip-top-outline
dart run tool/generate_object_texture.dart --top=red_bed_foot_up.png --rotations=2 --out=red_bed_foot_north.png --valign=bottom --outline=outside --skip-bottom-outline

# persons
dart run tool/generate_person_textures.dart
