# Battle model memory

The [assembly](../battle/presentation/model_heap.S) apply to all four profiles. Initialization calculates a signed reserve after accounting for trainers, background and special battle costs.

| Available reserve | Per model | Total moved from reserve |
|---|---:|---:|
| Below 0x150000 | 3.1875 MiB | 0 |
| 0x150000 through 0x34FFFF | 3.5 MiB | 0x140000 |
| At least 0x350000 | 4 MiB | 0x340000 |

Both upgrades leave at least 64 KiB in the reserve. The combined budget stays constant.

[The executable](../executable/models/battle_pool.S) shares the smallest tier as a 12.75 MiB pool. A local Battle Royal against three NPCs uses a 16 MiB pool, drawing 1536 KiB from trainer resources, 448 KiB from the arena, 1280 KiB from temporary storage and 64 KiB from the reserve. Each slot keeps its own graphics buffer for switching. The other tiers use separate heaps.
