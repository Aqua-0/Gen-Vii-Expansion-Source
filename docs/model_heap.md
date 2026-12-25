# Battle model memory

The [assembly](../battle/presentation/model_heap.S) and [shared layout](../profiles/um10/battle/presentation/model_heap.ld) apply to all four profiles. Battle allocates four separate model heaps. Initialization calculates a signed reserve after accounting for trainers, background and special battle costs.

| Available reserve | Per model | Total moved from reserve |
|---|---:|---:|
| Below 0x150000 | 3.1875 MiB | 0 |
| 0x150000 through 0x34FFFF | 3.5 MiB | 0x140000 |
| At least 0x350000 | 4 MiB | 0x340000 |

Both upgrades leave at least 64 KiB in the reserve. The combined budget stays constant. At file offset 0x33288 the patch sets the explicit model size at sp+0x58. The instructions at 0x33988 and 0x339A0 skip clearing that value and subtracting the original 64 KiB adjustment a second time.

