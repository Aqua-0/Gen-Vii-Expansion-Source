.syntax unified
.arm
@ r1 is the move ID and r2 is its animation phase. Return a088 member in r0.
.macro match_move id
    ldr ip,=\id
    cmp r1,ip
    bne 1f
.endm
.macro phase index, member
    cmp r2,#\index
    ldreq r0,=\member
    bxeq lr
.endm
.macro direct id,member
    ldr ip,=\id
    cmp r1,ip
    ldreq r0,=\member
    bxeq lr
.endm

@ Sequence members 1251 through 1255
.section .anim_1251,"ax"
    cmp r2,#0
    bne 2f
    direct 879, 1251  @ Electro Drift
    direct 878, 1252  @ Collision Course
    direct 824, 1253  @ Glacial Lance
    direct 877, 1254  @ Ruination
    direct 871, 1255  @ Torch Song
2:  b PATCH_SELECT_ASTRAL_BARRAGE_SEQUENCE
.ltorg

@ Sequence members 1256 through 1261
.section .anim_1256,"ax"
    cmp r2,#0
    bne 1f
    direct 893, 1256  @ Gigaton Hammer
1:
    cmp r2,#0
    bne 1f
    direct 800, 1257  @ Meteor Beam
1:
    cmp r2,#1
    bne 1f
    direct 800, 1258  @ Meteor Beam
1:
    cmp r2,#0
    bne 1f
    direct 901, 1259  @ Blood Moon
1:
    cmp r2,#0
    bne 1f
    direct 870, 1260  @ Flower Trick
1:
    cmp r2,#0
    bne 1f
    direct 833, 1261  @ Raging Fury
1:
2:  b BATTLE_TARGET_118580
.ltorg

@ Sequence members 1262 through 1282
.section .anim_1262,"ax"
    match_move 781  @ Behemoth Blade
    phase 0, 1262
1:
    match_move 782  @ Behemoth Bash
    phase 0, 1263
1:
    match_move 820  @ Dragon Energy
    phase 0, 1264
1:
    match_move 796  @ Steel Beam
    phase 0, 1265
1:
    match_move 874  @ Make It Rain
    phase 0, 1266
1:
    match_move 819  @ Thunder Cage
    phase 0, 1267
1:
    match_move 905  @ Electro Shot
    phase 0, 1268
1:
    match_move 905  @ Electro Shot
    phase 1, 1269
1:
    match_move 876  @ Hydro Steam
    phase 0, 1270
1:
    match_move 890  @ Armor Cannon
    phase 0, 1271
1:
    match_move 919  @ Malignant Chain
    phase 0, 1272
1:
    match_move 831  @ Springtide Storm
    phase 0, 1273
1:
    match_move 846  @ Bleakwind Storm
    phase 0, 1274
1:
    match_move 847  @ Wildbolt Storm
    phase 0, 1275
1:
    match_move 848  @ Sandsear Storm
    phase 0, 1276
1:
    match_move 862  @ Glaive Rush
    phase 0, 1277
1:
    match_move 817  @ Wicked Blow
    phase 0, 1278
1:
    match_move 843  @ Triple Arrows
    phase 0, 1279
1:
    match_move 910  @ Mighty Cleave
    phase 0, 1280
1:
    match_move 818  @ Surging Strikes
    phase 0, 1281
    phase 1, 1281
    phase 2, 1281
    phase 3, 1281
    phase 4, 1281
    phase 5, 1281
1:
    match_move 860  @ Population Bomb
    phase 0, 1282
    phase 1, 1282
    phase 2, 1282
    phase 3, 1282
    phase 4, 1282
    phase 5, 1282
    phase 6, 1282
    phase 7, 1282
    phase 8, 1282
    phase 9, 1282
1:
2:  b BATTLE_TARGET_118620
.ltorg

@ Sequence members 1283 through 1292
.section .anim_1283,"ax"
    match_move 780  @ Pyro Ball
    phase 0, 1283
1:
    match_move 745  @ Snipe Shot
    phase 0, 1284
1:
    match_move 845  @ Ceaseless Edge
    phase 0, 1285
1:
    match_move 830  @ Stone Axe
    phase 0, 1286
1:
    match_move 834  @ Wave Crash
    phase 0, 1287
1:
    match_move 835  @ Chloroblast
    phase 0, 1288
1:
    match_move 821  @ Freezing Glare
    phase 0, 1289
1:
    match_move 822  @ Fiery Wrath
    phase 0, 1290
1:
    match_move 823  @ Thunderous Kick
    phase 0, 1291
1:
    match_move 855  @ Lumina Crash
    phase 0, 1292
1:
2:  b BATTLE_TARGET_118700
.ltorg

@ Sequence members 1293 through 1302
.section .anim_1293,"ax"
    match_move 891  @ Bitter Blade
    phase 0, 1293
1:
    match_move 869  @ Kowtow Cleave
    phase 0, 1294
1:
    match_move 872  @ Aqua Step
    phase 0, 1295
1:
    match_move 875  @ Psyblade
    phase 0, 1296
1:
    match_move 857  @ Jet Punch
    phase 0, 1297
1:
    match_move 889  @ Rage Fist
    phase 0, 1298
1:
    match_move 844  @ Infernal Parade
    phase 0, 1299
1:
    match_move 840  @ Esper Wing
    phase 0, 1300
1:
    match_move 841  @ Bitter Malice
    phase 0, 1301
1:
    match_move 836  @ Mountain Gale
    phase 0, 1302
1:
2:  b BATTLE_TARGET_118A40
.ltorg

@ Sequence members 1303 through 1312
.section .anim_1303,"ax"
    match_move 744  @ Dynamax Cannon
    phase 0, 1303
1:
    match_move 786  @ Overdrive
    phase 0, 1304
1:
    match_move 797  @ Expanding Force
    phase 0, 1305
1:
    match_move 804  @ Rising Voltage
    phase 0, 1306
1:
    match_move 802  @ Misty Explosion
    phase 0, 1307
1:
    match_move 854  @ Last Respects
    phase 0, 1308
1:
    match_move 861  @ Ice Spinner
    phase 0, 1309
1:
    match_move 887  @ Hyper Drill
    phase 0, 1310
1:
    match_move 909  @ Thunderclap
    phase 0, 1311
1:
    match_move 914  @ Alluring Voice
    phase 0, 1312
1:
2:  b BATTLE_TARGET_118B80
.ltorg

@ Sequence members 1313 through 1322
.section .anim_1313,"ax"
    match_move 746  @ Jaw Lock
    phase 0, 1313
1:
    match_move 754  @ Bolt Beak
    phase 0, 1314
1:
    match_move 755  @ Fishious Rend
    phase 0, 1315
1:
    match_move 838  @ Headlong Rush
    phase 0, 1316
1:
    match_move 839  @ Barb Barrage
    phase 0, 1317
1:
    match_move 892  @ Double Shock
    phase 0, 1318
1:
    match_move 895  @ Aqua Cutter
    phase 0, 1319
1:
    match_move 907  @ Fickle Beam
    phase 0, 1320
1:
    match_move 917  @ Psychic Noise
    phase 0, 1321
1:
    match_move 885  @ Trailblaze
    phase 0, 1322
1:
2:  b BATTLE_TARGET_118CC0
.ltorg

@ Sequence members 1323 through 1342
.section .anim_1323,"ax"
    match_move 749  @ Tar Shot
    phase 0, 1323
1:
    match_move 750  @ Magic Powder
    phase 0, 1324
1:
    match_move 753  @ Octolock
    phase 0, 1325
1:
    match_move 775  @ Clangorous Soul
    phase 0, 1326
1:
    match_move 776  @ Body Press
    phase 0, 1327
1:
    match_move 777  @ Decorate
    phase 0, 1328
1:
    match_move 778  @ Drum Beating
    phase 0, 1329
1:
    match_move 779  @ Snap Trap
    phase 0, 1330
1:
    match_move 784  @ Breaking Swipe
    phase 0, 1331
1:
    match_move 785  @ Branch Poke
    phase 0, 1332
1:
    match_move 787  @ Apple Acid
    phase 0, 1333
1:
    match_move 789  @ Spirit Break
    phase 0, 1334
1:
    match_move 790  @ Strange Steam
    phase 0, 1335
1:
    match_move 791  @ Life Dew
    phase 0, 1336
1:
    match_move 793  @ False Surrender
    phase 0, 1337
1:
    match_move 794  @ Meteor Assault
    phase 0, 1338
1:
    match_move 798  @ Steel Roller
    phase 0, 1339
1:
    match_move 803  @ Grassy Glide
    phase 0, 1340
1:
    match_move 807  @ Burning Jealousy
    phase 0, 1341
1:
    match_move 827  @ Dire Claw
    phase 0, 1342
1:
2:  b BATTLE_TARGET_118E00
.ltorg

@ Sequence members 1344 through 1363
.section .anim_1344,"ax"
    match_move 748  @ No Retreat
    phase 0, 1344
1:
    match_move 792  @ Obstruct
    phase 0, 1345
1:
    match_move 810  @ Corrosive Gas
    phase 0, 1346
1:
    match_move 811  @ Coaching
    phase 0, 1347
1:
    match_move 816  @ Jungle Healing
    phase 0, 1348
1:
    match_move 826  @ Eerie Spell
    phase 0, 1349
1:
    match_move 828  @ Psyshield Bash
    phase 0, 1350
1:
    match_move 829  @ Power Shift
    phase 0, 1351
1:
    match_move 832  @ Mystical Power
    phase 0, 1352
1:
    match_move 837  @ Victory Dance
    phase 0, 1353
1:
    match_move 842  @ Shelter
    phase 0, 1354
1:
    match_move 849  @ Lunar Blessing
    phase 0, 1355
1:
    match_move 850  @ Take Heart
    phase 0, 1356
1:
    match_move 853  @ Axe Kick
    phase 0, 1357
1:
    match_move 858  @ Spicy Extract
    phase 0, 1358
1:
    match_move 859  @ Spin Out
    phase 0, 1359
1:
    match_move 866  @ Mortal Spin
    phase 0, 1360
1:
    match_move 884  @ Pounce
    phase 0, 1361
1:
    match_move 886  @ Chilling Water
    phase 0, 1362
1:
    match_move 913  @ Dragon Cheer
    phase 0, 1363
1:
2:  b PATCH_SOUL_DANCE
.ltorg

@ Sequence members 1364 through 1383
.section .anim_1364,"ax"
    match_move 747  @ Stuff Cheeks
    phase 0, 1364
1:
    match_move 752  @ Teatime
    phase 0, 1365
1:
    match_move 756  @ Court Change
    phase 0, 1366
1:
    match_move 783  @ Aura Wheel
    phase 0, 1367
1:
    match_move 788  @ Grav Apple
    phase 0, 1368
1:
    match_move 801  @ Shell Side Arm
    phase 0, 1369
1:
    match_move 806  @ Skitter Smack
    phase 0, 1370
1:
    match_move 808  @ Lash Out
    phase 0, 1371
1:
    match_move 809  @ Poltergeist
    phase 0, 1372
1:
    match_move 852  @ Silk Trap
    phase 0, 1373
1:
    match_move 856  @ Order Up
    phase 0, 1374
1:
    match_move 867  @ Doodle
    phase 0, 1375
1:
    match_move 868  @ Fillet Away
    phase 0, 1376
1:
    match_move 873  @ Raging Bull
    phase 0, 1377
1:
    match_move 882  @ Tidy Up
    phase 0, 1378
1:
    match_move 883  @ Snowscape
    phase 0, 1379
1:
    match_move 903  @ Syrup Bomb
    phase 0, 1380
1:
    match_move 908  @ Burning Bulwark
    phase 0, 1381
1:
    match_move 912  @ Hard Press
    phase 0, 1382
1:
    match_move 918  @ Upper Hand
    phase 0, 1383
1:
2:  b BATTLE_TARGET_119240
.ltorg

@ Sequence members 1384 through 1403
.section .anim_1384,"ax"
    match_move 742  @ Double Iron Bash
    phase 0, 1384
    phase 1, 1384
    phase 2, 1384
    phase 3, 1384
    phase 4, 1384
    phase 5, 1384
1:
    match_move 751  @ Dragon Darts
    phase 0, 1385
    phase 1, 1385
    phase 2, 1385
    phase 3, 1385
    phase 4, 1385
    phase 5, 1385
1:
    match_move 799  @ Scale Shot
    phase 0, 1386
    phase 1, 1386
    phase 2, 1386
    phase 3, 1386
    phase 4, 1386
    phase 5, 1386
1:
    match_move 805  @ Terrain Pulse
    phase 0, 1387
1:
    match_move 814  @ Dual Wingbeat
    phase 0, 1388
    phase 1, 1388
    phase 2, 1388
    phase 3, 1388
    phase 4, 1388
    phase 5, 1388
1:
    match_move 851  @ Tera Blast
    phase 0, 1389
1:
    match_move 863  @ Revival Blessing
    phase 0, 1390
1:
    match_move 865  @ Triple Dive
    phase 0, 1391
    phase 1, 1391
    phase 2, 1391
    phase 3, 1391
    phase 4, 1391
    phase 5, 1391
1:
    match_move 880  @ Shed Tail
    phase 0, 1392
1:
    match_move 881  @ Chilly Reception
    phase 0, 1393
1:
    match_move 888  @ Twin Beam
    phase 0, 1394
    phase 1, 1394
    phase 2, 1394
    phase 3, 1394
    phase 4, 1394
    phase 5, 1394
1:
    match_move 894  @ Comeuppance
    phase 0, 1395
1:
    match_move 896  @ Blazing Torque
    phase 0, 1396
1:
    match_move 897  @ Wicked Torque
    phase 0, 1397
1:
    match_move 898  @ Noxious Torque
    phase 0, 1398
1:
    match_move 899  @ Combat Torque
    phase 0, 1399
1:
    match_move 900  @ Magical Torque
    phase 0, 1400
1:
    match_move 904  @ Ivy Cudgel
    phase 0, 1401
1:
    match_move 911  @ Tachyon Cutter
    phase 0, 1402
    phase 1, 1402
    phase 2, 1402
    phase 3, 1402
    phase 4, 1402
    phase 5, 1402
1:
    match_move 916  @ Supercell Slam
    phase 0, 1403
1:
2:  b BATTLE_TARGET_1194C0
.ltorg
