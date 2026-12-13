-- scripts/gen_cbk_lean.py ile üretilir.
import MevzuatLean.Hukuk.Atif
namespace Mevzuat.Hukuk.Cbk
open Mevzuat.Hukuk
def gun : Gun := 20261212
def yrr : List Olay := [.yururlugeGiris none]
def mlg : List Olay := [.yururlugeGiris none, .ilga none "metin"]
def ipt : List Olay := [.yururlugeGiris none, .iptal none none]
def n_cbk_1 : NormVerisi := ⟨⟨.cbk, 1, some 5⟩, yrr, (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos) 2016 ⟨⟨.madde, 63, 0⟩, yrr, [], false⟩ .bos) 2017 ⟨⟨.madde, 63, 1⟩, yrr, [], false⟩ (.dugum .bos 2464 ⟨⟨.madde, 77, 0⟩, yrr, [], false⟩ .bos)) 3040 ⟨⟨.madde, 95, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 3520 ⟨⟨.madde, 110, 0⟩, yrr, [], false⟩ .bos) 4000 ⟨⟨.madde, 125, 0⟩, yrr, [], false⟩ .bos) 4032 ⟨⟨.madde, 126, 0⟩, yrr, [], false⟩ (.dugum .bos 5120 ⟨⟨.madde, 160, 0⟩, yrr, [], false⟩ .bos))) 5856 ⟨⟨.madde, 183, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 6592 ⟨⟨.madde, 206, 0⟩, yrr, [], false⟩ .bos) 6624 ⟨⟨.madde, 207, 0⟩, yrr, [], false⟩ .bos) 6656 ⟨⟨.madde, 208, 0⟩, yrr, [], false⟩ (.dugum .bos 7072 ⟨⟨.madde, 221, 0⟩, yrr, [], false⟩ .bos)) 7200 ⟨⟨.madde, 225, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 7266 ⟨⟨.madde, 227, 2⟩, yrr, [], false⟩ .bos) 7328 ⟨⟨.madde, 229, 0⟩, yrr, [], false⟩ .bos) 7712 ⟨⟨.madde, 241, 0⟩, yrr, [], false⟩ (.dugum .bos 8064 ⟨⟨.madde, 252, 0⟩, yrr, [], false⟩ .bos)))) 8832 ⟨⟨.madde, 276, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 9120 ⟨⟨.madde, 285, 0⟩, yrr, [], false⟩ .bos) 9216 ⟨⟨.madde, 288, 0⟩, yrr, [], false⟩ .bos) 10240 ⟨⟨.madde, 320, 0⟩, yrr, [], false⟩ (.dugum .bos 10464 ⟨⟨.madde, 327, 0⟩, yrr, [], false⟩ .bos)) 10720 ⟨⟨.madde, 335, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 10880 ⟨⟨.madde, 340, 0⟩, yrr, [], false⟩ .bos) 10944 ⟨⟨.madde, 342, 0⟩, yrr, [], false⟩ .bos) 11232 ⟨⟨.madde, 351, 0⟩, yrr, [], false⟩ (.dugum .bos 12032 ⟨⟨.madde, 376, 0⟩, yrr, [], false⟩ .bos))) 12672 ⟨⟨.madde, 396, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 13344 ⟨⟨.madde, 417, 0⟩, yrr, [], false⟩ .bos) 13568 ⟨⟨.madde, 424, 0⟩, yrr, [], false⟩ .bos) 14688 ⟨⟨.madde, 459, 0⟩, yrr, [], false⟩ (.dugum .bos 15040 ⟨⟨.madde, 470, 0⟩, yrr, [], false⟩ .bos)) 15584 ⟨⟨.madde, 487, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 16704 ⟨⟨.madde, 522, 0⟩, yrr, [], false⟩ .bos) 16928 ⟨⟨.madde, 529, 0⟩, yrr, [], false⟩ .bos) 17248 ⟨⟨.madde, 539, 0⟩, yrr, [], false⟩ (.dugum .bos 640096 ⟨⟨.gecici, 3, 0⟩, yrr, [], false⟩ .bos))))), false, gun⟩
def n_cbk_2 : NormVerisi := ⟨⟨.cbk, 2, some 5⟩, yrr, (.dugum (.dugum (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos) 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos) 1664 ⟨⟨.madde, 52, 0⟩, yrr, [], false⟩ (.dugum .bos 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos)), false, gun⟩
def n_cbk_4 : NormVerisi := ⟨⟨.cbk, 4, some 5⟩, yrr, (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 1600 ⟨⟨.madde, 50, 0⟩, yrr, [], false⟩ .bos) 1760 ⟨⟨.madde, 55, 0⟩, yrr, [], false⟩ .bos) 1792 ⟨⟨.madde, 56, 0⟩, yrr, [], false⟩ (.dugum .bos 2304 ⟨⟨.madde, 72, 0⟩, yrr, [], false⟩ .bos)) 2912 ⟨⟨.madde, 91, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3200 ⟨⟨.madde, 100, 0⟩, yrr, [], false⟩ .bos) 4032 ⟨⟨.madde, 126, 0⟩, yrr, [], false⟩ (.dugum .bos 4960 ⟨⟨.madde, 155, 0⟩, yrr, [], false⟩ .bos))) 5280 ⟨⟨.madde, 165, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 5312 ⟨⟨.madde, 166, 0⟩, yrr, [], false⟩ .bos) 5856 ⟨⟨.madde, 183, 0⟩, yrr, [], false⟩ (.dugum .bos 6400 ⟨⟨.madde, 200, 0⟩, yrr, [], false⟩ .bos)) 7136 ⟨⟨.madde, 223, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7520 ⟨⟨.madde, 235, 0⟩, yrr, [], false⟩ .bos) 8192 ⟨⟨.madde, 256, 0⟩, yrr, [], false⟩ (.dugum .bos 8992 ⟨⟨.madde, 281, 0⟩, yrr, [], false⟩ .bos)))) 9952 ⟨⟨.madde, 311, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 10336 ⟨⟨.madde, 323, 0⟩, yrr, [], false⟩ .bos) 10912 ⟨⟨.madde, 341, 0⟩, yrr, [], false⟩ .bos) 11008 ⟨⟨.madde, 344, 0⟩, yrr, [], false⟩ (.dugum .bos 11200 ⟨⟨.madde, 350, 0⟩, yrr, [], false⟩ .bos)) 11392 ⟨⟨.madde, 356, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 11424 ⟨⟨.madde, 357, 0⟩, yrr, [], false⟩ .bos) 12256 ⟨⟨.madde, 383, 0⟩, yrr, [], false⟩ (.dugum .bos 13696 ⟨⟨.madde, 428, 0⟩, yrr, [], false⟩ .bos))) 14240 ⟨⟨.madde, 445, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 14912 ⟨⟨.madde, 466, 0⟩, yrr, [], false⟩ .bos) 14944 ⟨⟨.madde, 467, 0⟩, yrr, [], false⟩ (.dugum .bos 15232 ⟨⟨.madde, 476, 0⟩, yrr, [], false⟩ .bos)) 15488 ⟨⟨.madde, 484, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 15552 ⟨⟨.madde, 486, 0⟩, yrr, [], false⟩ .bos) 16064 ⟨⟨.madde, 502, 0⟩, yrr, [], false⟩ (.dugum .bos 16608 ⟨⟨.madde, 519, 0⟩, yrr, [], false⟩ .bos))))) 16960 ⟨⟨.madde, 530, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 17952 ⟨⟨.madde, 561, 0⟩, yrr, [], false⟩ .bos) 17984 ⟨⟨.madde, 562, 0⟩, yrr, [], false⟩ .bos) 18944 ⟨⟨.madde, 592, 0⟩, yrr, [], false⟩ (.dugum .bos 19328 ⟨⟨.madde, 604, 0⟩, yrr, [], false⟩ .bos)) 19360 ⟨⟨.madde, 605, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 19488 ⟨⟨.madde, 609, 0⟩, yrr, [], false⟩ .bos) 19521 ⟨⟨.madde, 610, 1⟩, yrr, [], false⟩ (.dugum .bos 19552 ⟨⟨.madde, 611, 0⟩, yrr, [], false⟩ .bos))) 19648 ⟨⟨.madde, 614, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 19936 ⟨⟨.madde, 623, 0⟩, yrr, [], false⟩ .bos) 20352 ⟨⟨.madde, 636, 0⟩, yrr, [], false⟩ (.dugum .bos 20384 ⟨⟨.madde, 637, 0⟩, yrr, [], false⟩ .bos)) 21152 ⟨⟨.madde, 661, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 21184 ⟨⟨.madde, 662, 0⟩, yrr, [], false⟩ .bos) 21536 ⟨⟨.madde, 673, 0⟩, yrr, [], false⟩ (.dugum .bos 21568 ⟨⟨.madde, 674, 0⟩, yrr, [], false⟩ .bos)))) 21984 ⟨⟨.madde, 687, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 23072 ⟨⟨.madde, 721, 0⟩, yrr, [], false⟩ .bos) 23232 ⟨⟨.madde, 726, 0⟩, yrr, [], false⟩ (.dugum .bos 23936 ⟨⟨.madde, 748, 0⟩, yrr, [], false⟩ .bos)) 23968 ⟨⟨.madde, 749, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 24707 ⟨⟨.madde, 772, 3⟩, yrr, [], false⟩ .bos) 24708 ⟨⟨.madde, 772, 4⟩, yrr, [], false⟩ (.dugum .bos 24709 ⟨⟨.madde, 772, 5⟩, yrr, [], false⟩ .bos))) 24710 ⟨⟨.madde, 772, 6⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 24711 ⟨⟨.madde, 772, 7⟩, yrr, [], false⟩ .bos) 24718 ⟨⟨.madde, 772, 14⟩, yrr, [], false⟩ (.dugum .bos 24768 ⟨⟨.madde, 774, 0⟩, yrr, [], false⟩ .bos)) 25024 ⟨⟨.madde, 782, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 25354 ⟨⟨.madde, 792, 10⟩, yrr, [], false⟩ .bos) 25373 ⟨⟨.madde, 792, 29⟩, yrr, [], false⟩ (.dugum .bos 640128 ⟨⟨.gecici, 4, 0⟩, yrr, [], false⟩ .bos)))))), false, gun⟩
def n_cbk_5 : NormVerisi := ⟨⟨.cbk, 5, some 5⟩, yrr, (.dugum .bos 736 ⟨⟨.madde, 23, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_6 : NormVerisi := ⟨⟨.cbk, 6, some 5⟩, yrr, (.dugum (.dugum .bos 512 ⟨⟨.madde, 16, 0⟩, yrr, [], false⟩ .bos) 864 ⟨⟨.madde, 27, 0⟩, yrr, [], false⟩ (.dugum .bos 896 ⟨⟨.madde, 28, 0⟩, yrr, [], false⟩ .bos)), false, gun⟩
def n_cbk_7 : NormVerisi := ⟨⟨.cbk, 7, some 5⟩, yrr, (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_11 : NormVerisi := ⟨⟨.cbk, 11, some 5⟩, yrr, (.dugum .bos 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_12 : NormVerisi := ⟨⟨.cbk, 12, some 5⟩, yrr, (.dugum .bos 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_13 : NormVerisi := ⟨⟨.cbk, 13, some 5⟩, yrr, (.dugum (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos) 640 ⟨⟨.madde, 20, 0⟩, yrr, [], false⟩ (.dugum .bos 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ .bos)), false, gun⟩
def n_cbk_14 : NormVerisi := ⟨⟨.cbk, 14, some 5⟩, yrr, (.dugum (.dugum .bos 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos) 832 ⟨⟨.madde, 26, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_23 : NormVerisi := ⟨⟨.cbk, 23, some 5⟩, yrr, (.dugum .bos 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_25 : NormVerisi := ⟨⟨.cbk, 25, some 5⟩, yrr, (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_34 : NormVerisi := ⟨⟨.cbk, 34, some 5⟩, yrr, (.dugum (.dugum .bos 288 ⟨⟨.madde, 9, 0⟩, yrr, [], false⟩ .bos) 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_38 : NormVerisi := ⟨⟨.cbk, 38, some 5⟩, yrr, (.dugum (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos) 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos) 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos)), false, gun⟩
def n_cbk_47 : NormVerisi := ⟨⟨.cbk, 47, some 5⟩, yrr, (.dugum .bos 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_49 : NormVerisi := ⟨⟨.cbk, 49, some 5⟩, yrr, (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_63 : NormVerisi := ⟨⟨.cbk, 63, some 5⟩, yrr, (.dugum (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos) 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_117 : NormVerisi := ⟨⟨.cbk, 117, some 5⟩, yrr, (.dugum (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos) 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_120 : NormVerisi := ⟨⟨.cbk, 120, some 5⟩, yrr, (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_125 : NormVerisi := ⟨⟨.cbk, 125, some 5⟩, yrr, (.dugum (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos) 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ (.dugum .bos 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos)), false, gun⟩
def n_cbk_126 : NormVerisi := ⟨⟨.cbk, 126, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_127 : NormVerisi := ⟨⟨.cbk, 127, some 5⟩, yrr, (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_130 : NormVerisi := ⟨⟨.cbk, 130, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_131 : NormVerisi := ⟨⟨.cbk, 131, some 5⟩, yrr, (.dugum .bos 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_136 : NormVerisi := ⟨⟨.cbk, 136, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_138 : NormVerisi := ⟨⟨.cbk, 138, some 5⟩, yrr, (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_cbk_140 : NormVerisi := ⟨⟨.cbk, 140, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_213 : NormVerisi := ⟨⟨.kanun, 213, none⟩, yrr, (.dugum .bos 8544 ⟨⟨.madde, 267, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_926 : NormVerisi := ⟨⟨.kanun, 926, none⟩, yrr, (.dugum .bos 3968 ⟨⟨.madde, 124, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_2828 : NormVerisi := ⟨⟨.kanun, 2828, none⟩, yrr, (.dugum .bos 320320 ⟨⟨.ek, 10, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_2942 : NormVerisi := ⟨⟨.kanun, 2942, none⟩, yrr, (.dugum .bos 960 ⟨⟨.madde, 30, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_3213 : NormVerisi := ⟨⟨.kanun, 3213, none⟩, yrr, (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_4447 : NormVerisi := ⟨⟨.kanun, 4447, none⟩, yrr, (.dugum (.dugum .bos 1600 ⟨⟨.madde, 50, 0⟩, yrr, [], false⟩ .bos) 1632 ⟨⟨.madde, 51, 0⟩, yrr, [], false⟩ (.dugum .bos 320064 ⟨⟨.ek, 2, 0⟩, yrr, [], false⟩ .bos)), false, gun⟩
def n_kanun_4734 : NormVerisi := ⟨⟨.kanun, 4734, none⟩, yrr, (.dugum .bos 704 ⟨⟨.madde, 22, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_4857 : NormVerisi := ⟨⟨.kanun, 4857, none⟩, yrr, (.dugum (.dugum .bos 1216 ⟨⟨.madde, 38, 0⟩, yrr, [], false⟩ .bos) 1248 ⟨⟨.madde, 39, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5015 : NormVerisi := ⟨⟨.kanun, 5015, none⟩, yrr, (.dugum .bos 512 ⟨⟨.madde, 16, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5018 : NormVerisi := ⟨⟨.kanun, 5018, none⟩, yrr, (.dugum .bos 1920 ⟨⟨.madde, 60, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5217 : NormVerisi := ⟨⟨.kanun, 5217, none⟩, yrr, (.dugum .bos 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5271 : NormVerisi := ⟨⟨.kanun, 5271, none⟩, yrr, (.dugum (.dugum .bos 3456 ⟨⟨.madde, 108, 0⟩, yrr, [], false⟩ .bos) 7552 ⟨⟨.madde, 236, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5429 : NormVerisi := ⟨⟨.kanun, 5429, none⟩, yrr, (.dugum .bos 1568 ⟨⟨.madde, 49, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5436 : NormVerisi := ⟨⟨.kanun, 5436, none⟩, yrr, (.dugum .bos 480 ⟨⟨.madde, 15, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5523 : NormVerisi := ⟨⟨.kanun, 5523, none⟩, yrr, (.dugum .bos 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5580 : NormVerisi := ⟨⟨.kanun, 5580, none⟩, yrr, (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5659 : NormVerisi := ⟨⟨.kanun, 5659, none⟩, yrr, (.dugum .bos 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_5746 : NormVerisi := ⟨⟨.kanun, 5746, none⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_6004 : NormVerisi := ⟨⟨.kanun, 6004, none⟩, yrr, (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_6831 : NormVerisi := ⟨⟨.kanun, 6831, none⟩, yrr, (.dugum .bos 320512 ⟨⟨.ek, 16, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_kanun_7174 : NormVerisi := ⟨⟨.kanun, 7174, none⟩, yrr, (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos)), false, gun⟩
def n_kanun_7432 : NormVerisi := ⟨⟨.kanun, 7432, none⟩, yrr, (.dugum .bos 288 ⟨⟨.madde, 9, 0⟩, yrr, [], false⟩ .bos), false, gun⟩
def n_khk_375 : NormVerisi := ⟨⟨.khk, 375, some 5⟩, yrr, (.dugum (.dugum (.dugum (.dugum .bos 320448 ⟨⟨.ek, 14, 0⟩, yrr, [], false⟩ .bos) 320736 ⟨⟨.ek, 23, 0⟩, yrr, [], false⟩ .bos) 320768 ⟨⟨.ek, 24, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 320800 ⟨⟨.ek, 25, 0⟩, yrr, [], false⟩ .bos) 320832 ⟨⟨.ek, 26, 0⟩, yrr, [], false⟩ .bos)) 320864 ⟨⟨.ek, 27, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 320896 ⟨⟨.ek, 28, 0⟩, yrr, [], false⟩ .bos) 320992 ⟨⟨.ek, 31, 0⟩, yrr, [], false⟩ .bos) 321056 ⟨⟨.ek, 33, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 640736 ⟨⟨.gecici, 23, 0⟩, yrr, [], false⟩ .bos) 640992 ⟨⟨.gecici, 31, 0⟩, yrr, [], false⟩ .bos))), false, gun⟩
def cbk_1_gec3 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.gecici, 3, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 33, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_gec3_khk_375_ek33 :
    cbk_1_gec3.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.gecici, 3, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_gec3.yer.yol gun = .yururlukte ∧
    cbk_1_gec3.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 33, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 33, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m10 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m10_kanun_5436_m15 :
    cbk_1_m10.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m10.yer.yol gun = .yururlukte ∧
    cbk_1_m10.atifVar ⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5436.kimlik = ⟨.kanun, 5436, none⟩ ∧
    n_kanun_5436.hukumDurumu ⟨⟨.madde, 15, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m63 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 63, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m63_khk_375_ek24 :
    cbk_1_m63.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 63, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m63.yer.yol gun = .yururlukte ∧
    cbk_1_m63.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m63h1 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 63, 1⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m63h1_khk_375_ek26 :
    cbk_1_m63h1.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 63, 1⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m63h1.yer.yol gun = .yururlukte ∧
    cbk_1_m63h1.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m77 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 77, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m77_khk_375_ek24 :
    cbk_1_m77.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 77, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m77.yer.yol gun = .yururlukte ∧
    cbk_1_m77.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m95 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 95, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m95_khk_375_ek24 :
    cbk_1_m95.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 95, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m95.yer.yol gun = .yururlukte ∧
    cbk_1_m95.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m110 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 110, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m110_khk_375_ek24 :
    cbk_1_m110.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 110, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m110.yer.yol gun = .yururlukte ∧
    cbk_1_m110.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m125 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 125, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m125_khk_375_ek24 :
    cbk_1_m125.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 125, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m125.yer.yol gun = .yururlukte ∧
    cbk_1_m125.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m126 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 126, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m126_khk_375_ek26 :
    cbk_1_m126.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 126, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m126.yer.yol gun = .yururlukte ∧
    cbk_1_m126.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m160 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 160, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5018, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m160_kanun_5018_m60 :
    cbk_1_m160.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 160, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m160.yer.yol gun = .yururlukte ∧
    cbk_1_m160.atifVar ⟨⟨.kanun, 5018, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5018.kimlik = ⟨.kanun, 5018, none⟩ ∧
    n_kanun_5018.hukumDurumu ⟨⟨.madde, 60, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_1_m160_khk_375_ek26 :
    cbk_1_m160.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 160, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m160.yer.yol gun = .yururlukte ∧
    cbk_1_m160.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m183 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 183, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m183_khk_375_ek24 :
    cbk_1_m183.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m183.yer.yol gun = .yururlukte ∧
    cbk_1_m183.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m206 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 206, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m206_khk_375_ek24 :
    cbk_1_m206.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 206, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m206.yer.yol gun = .yururlukte ∧
    cbk_1_m206.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m207 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 207, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m207_khk_375_ek25 :
    cbk_1_m207.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 207, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m207.yer.yol gun = .yururlukte ∧
    cbk_1_m207.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m208 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 208, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m208_khk_375_ek24 :
    cbk_1_m208.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 208, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m208.yer.yol gun = .yururlukte ∧
    cbk_1_m208.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m221 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 221, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m221_khk_375_ek24 :
    cbk_1_m221.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 221, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m221.yer.yol gun = .yururlukte ∧
    cbk_1_m221.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m225 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 225, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 13, some 5⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m225_cbk_13_m2 :
    cbk_1_m225.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 225, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m225.yer.yol gun = .yururlukte ∧
    cbk_1_m225.atifVar ⟨⟨.cbk, 13, some 5⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_cbk_13.kimlik = ⟨.cbk, 13, some 5⟩ ∧
    n_cbk_13.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m227h2 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 227, 2⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m227h2_khk_375_ek24 :
    cbk_1_m227h2.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 227, 2⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m227h2.yer.yol gun = .yururlukte ∧
    cbk_1_m227h2.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m229 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 229, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m229_khk_375_ek24 :
    cbk_1_m229.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 229, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m229.yer.yol gun = .yururlukte ∧
    cbk_1_m229.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m241 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 241, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m241_khk_375_ek24 :
    cbk_1_m241.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 241, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m241.yer.yol gun = .yururlukte ∧
    cbk_1_m241.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m252 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 252, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m252_khk_375_ek26 :
    cbk_1_m252.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 252, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m252.yer.yol gun = .yururlukte ∧
    cbk_1_m252.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m276 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 276, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m276_khk_375_ek24 :
    cbk_1_m276.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 276, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m276.yer.yol gun = .yururlukte ∧
    cbk_1_m276.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m285 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 285, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m285_khk_375_ek24 :
    cbk_1_m285.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 285, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m285.yer.yol gun = .yururlukte ∧
    cbk_1_m285.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m288 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 288, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m288_khk_375_ek24 :
    cbk_1_m288.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 288, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m288.yer.yol gun = .yururlukte ∧
    cbk_1_m288.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m320 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 320, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m320_khk_375_ek24 :
    cbk_1_m320.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 320, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m320.yer.yol gun = .yururlukte ∧
    cbk_1_m320.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m327 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 327, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m327_khk_375_ek24 :
    cbk_1_m327.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 327, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m327.yer.yol gun = .yururlukte ∧
    cbk_1_m327.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m335 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 335, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m335_khk_375_ek25 :
    cbk_1_m335.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 335, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m335.yer.yol gun = .yururlukte ∧
    cbk_1_m335.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m340 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 340, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m340_khk_375_ek24 :
    cbk_1_m340.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 340, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m340.yer.yol gun = .yururlukte ∧
    cbk_1_m340.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m342 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 342, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m342_khk_375_ek26 :
    cbk_1_m342.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 342, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m342.yer.yol gun = .yururlukte ∧
    cbk_1_m342.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m351 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 351, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m351_khk_375_ek25 :
    cbk_1_m351.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 351, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m351.yer.yol gun = .yururlukte ∧
    cbk_1_m351.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m376 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 376, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m376_khk_375_ek24 :
    cbk_1_m376.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 376, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m376.yer.yol gun = .yururlukte ∧
    cbk_1_m376.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m396 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 396, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m396_khk_375_ek24 :
    cbk_1_m396.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 396, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m396.yer.yol gun = .yururlukte ∧
    cbk_1_m396.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m417 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 417, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m417_khk_375_ek24 :
    cbk_1_m417.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 417, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m417.yer.yol gun = .yururlukte ∧
    cbk_1_m417.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m424 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 424, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m424_khk_375_ek24 :
    cbk_1_m424.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 424, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m424.yer.yol gun = .yururlukte ∧
    cbk_1_m424.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m459 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 459, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m459_khk_375_ek24 :
    cbk_1_m459.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 459, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m459.yer.yol gun = .yururlukte ∧
    cbk_1_m459.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m470 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 470, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m470_khk_375_ek24 :
    cbk_1_m470.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 470, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m470.yer.yol gun = .yururlukte ∧
    cbk_1_m470.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m487 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 487, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m487_khk_375_ek24 :
    cbk_1_m487.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 487, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m487.yer.yol gun = .yururlukte ∧
    cbk_1_m487.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m522 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 522, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5015, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m522_kanun_3213_m7 :
    cbk_1_m522.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 522, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m522.yer.yol gun = .yururlukte ∧
    cbk_1_m522.atifVar ⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_3213.kimlik = ⟨.kanun, 3213, none⟩ ∧
    n_kanun_3213.hukumDurumu ⟨⟨.madde, 7, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_1_m522_kanun_5015_m16 :
    cbk_1_m522.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 522, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m522.yer.yol gun = .yururlukte ∧
    cbk_1_m522.atifVar ⟨⟨.kanun, 5015, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5015.kimlik = ⟨.kanun, 5015, none⟩ ∧
    n_kanun_5015.hukumDurumu ⟨⟨.madde, 16, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m529 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 529, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5523, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m529_kanun_5523_m10 :
    cbk_1_m529.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 529, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m529.yer.yol gun = .yururlukte ∧
    cbk_1_m529.atifVar ⟨⟨.kanun, 5523, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5523.kimlik = ⟨.kanun, 5523, none⟩ ∧
    n_kanun_5523.hukumDurumu ⟨⟨.madde, 10, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_1_m539 : KaynakHukum := ⟨⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 539, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 14, some 5⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6004, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_1_m539_cbk_14_m26 :
    cbk_1_m539.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 539, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m539.yer.yol gun = .yururlukte ∧
    cbk_1_m539.atifVar ⟨⟨.cbk, 14, some 5⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩ = true ∧
    n_cbk_14.kimlik = ⟨.cbk, 14, some 5⟩ ∧
    n_cbk_14.hukumDurumu ⟨⟨.madde, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_1_m539_kanun_6004_m11 :
    cbk_1_m539.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 539, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m539.yer.yol gun = .yururlukte ∧
    cbk_1_m539.atifVar ⟨⟨.kanun, 6004, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_6004.kimlik = ⟨.kanun, 6004, none⟩ ∧
    n_kanun_6004.hukumDurumu ⟨⟨.madde, 11, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_1_m539_khk_375_ek24 :
    cbk_1_m539.yer = ⟨⟨.cbk, 1, some 5⟩, ⟨⟨.madde, 539, 0⟩, none, none⟩⟩ ∧ n_cbk_1.hukumDurumu cbk_1_m539.yer.yol gun = .yururlukte ∧
    cbk_1_m539.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_2_m52 : KaynakHukum := ⟨⟨⟨.cbk, 2, some 5⟩, ⟨⟨.madde, 52, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 2, some 5⟩, some ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩]⟩
theorem cbk_2_m52_cbk_2_gec1 :
    cbk_2_m52.yer = ⟨⟨.cbk, 2, some 5⟩, ⟨⟨.madde, 52, 0⟩, none, none⟩⟩ ∧ n_cbk_2.hukumDurumu cbk_2_m52.yer.yol gun = .yururlukte ∧
    cbk_2_m52.atifVar ⟨⟨.cbk, 2, some 5⟩, some ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩ = true ∧
    n_cbk_2.kimlik = ⟨.cbk, 2, some 5⟩ ∧
    n_cbk_2.hukumDurumu ⟨⟨.gecici, 1, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_gec4 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.gecici, 4, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.gecici, 31, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_gec4_khk_375_gec31 :
    cbk_4_gec4.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.gecici, 4, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_gec4.yer.yol gun = .yururlukte ∧
    cbk_4_gec4.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.gecici, 31, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.gecici, 31, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m50 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 50, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m50_khk_375_ek25 :
    cbk_4_m50.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 50, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m50.yer.yol gun = .yururlukte ∧
    cbk_4_m50.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m55 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 55, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m55_khk_375_ek24 :
    cbk_4_m55.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 55, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m55.yer.yol gun = .yururlukte ∧
    cbk_4_m55.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m56 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 56, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m56_khk_375_ek26 :
    cbk_4_m56.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 56, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m56.yer.yol gun = .yururlukte ∧
    cbk_4_m56.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m72 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5659, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m72_kanun_5659_m10 :
    cbk_4_m72.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m72.yer.yol gun = .yururlukte ∧
    cbk_4_m72.atifVar ⟨⟨.kanun, 5659, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5659.kimlik = ⟨.kanun, 5659, none⟩ ∧
    n_kanun_5659.hukumDurumu ⟨⟨.madde, 10, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m91 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 91, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m91_khk_375_ek26 :
    cbk_4_m91.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 91, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m91.yer.yol gun = .yururlukte ∧
    cbk_4_m91.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m100 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 100, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m100_khk_375_ek25 :
    cbk_4_m100.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 100, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m100.yer.yol gun = .yururlukte ∧
    cbk_4_m100.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m100_khk_375_ek28 :
    cbk_4_m100.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 100, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m100.yer.yol gun = .yururlukte ∧
    cbk_4_m100.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 28, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m100_khk_375_ek31 :
    cbk_4_m100.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 100, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m100.yer.yol gun = .yururlukte ∧
    cbk_4_m100.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 31, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m126 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 126, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m126_khk_375_ek24 :
    cbk_4_m126.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 126, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m126.yer.yol gun = .yururlukte ∧
    cbk_4_m126.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m155 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 155, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m155_khk_375_ek26 :
    cbk_4_m155.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 155, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m155.yer.yol gun = .yururlukte ∧
    cbk_4_m155.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m165 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 165, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m165_khk_375_ek25 :
    cbk_4_m165.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 165, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m165.yer.yol gun = .yururlukte ∧
    cbk_4_m165.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m166 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 166, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m166_khk_375_ek24 :
    cbk_4_m166.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 166, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m166.yer.yol gun = .yururlukte ∧
    cbk_4_m166.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m166_khk_375_ek26 :
    cbk_4_m166.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 166, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m166.yer.yol gun = .yururlukte ∧
    cbk_4_m166.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m183 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 183, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m183_khk_375_ek25 :
    cbk_4_m183.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m183.yer.yol gun = .yururlukte ∧
    cbk_4_m183.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m200 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 200, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m200_khk_375_ek25 :
    cbk_4_m200.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 200, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m200.yer.yol gun = .yururlukte ∧
    cbk_4_m200.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m200_khk_375_ek28 :
    cbk_4_m200.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 200, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m200.yer.yol gun = .yururlukte ∧
    cbk_4_m200.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 28, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m223 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 223, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m223_khk_375_ek24 :
    cbk_4_m223.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 223, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m223.yer.yol gun = .yururlukte ∧
    cbk_4_m223.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m235 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 235, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 27, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m235_khk_375_ek23 :
    cbk_4_m235.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 235, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m235.yer.yol gun = .yururlukte ∧
    cbk_4_m235.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 23, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m235_khk_375_ek24 :
    cbk_4_m235.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 235, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m235.yer.yol gun = .yururlukte ∧
    cbk_4_m235.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m235_khk_375_ek25 :
    cbk_4_m235.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 235, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m235.yer.yol gun = .yururlukte ∧
    cbk_4_m235.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m235_khk_375_ek26 :
    cbk_4_m235.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 235, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m235.yer.yol gun = .yururlukte ∧
    cbk_4_m235.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m235_khk_375_ek27 :
    cbk_4_m235.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 235, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m235.yer.yol gun = .yururlukte ∧
    cbk_4_m235.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 27, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 27, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m235_khk_375_ek31 :
    cbk_4_m235.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 235, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m235.yer.yol gun = .yururlukte ∧
    cbk_4_m235.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 31, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m256 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 256, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m256_khk_375_ek23 :
    cbk_4_m256.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 256, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m256.yer.yol gun = .yururlukte ∧
    cbk_4_m256.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 23, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m256_khk_375_ek26 :
    cbk_4_m256.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 256, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m256.yer.yol gun = .yururlukte ∧
    cbk_4_m256.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m281 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 281, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m281_khk_375_ek24 :
    cbk_4_m281.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 281, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m281.yer.yol gun = .yururlukte ∧
    cbk_4_m281.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m311 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 311, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m311_khk_375_ek24 :
    cbk_4_m311.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 311, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m311.yer.yol gun = .yururlukte ∧
    cbk_4_m311.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m311_khk_375_ek26 :
    cbk_4_m311.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 311, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m311.yer.yol gun = .yururlukte ∧
    cbk_4_m311.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m323 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 323, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m323_khk_375_ek26 :
    cbk_4_m323.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 323, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m323.yer.yol gun = .yururlukte ∧
    cbk_4_m323.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m341 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 341, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5217, none⟩, some ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m341_kanun_5217_gec1 :
    cbk_4_m341.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m341.yer.yol gun = .yururlukte ∧
    cbk_4_m341.atifVar ⟨⟨.kanun, 5217, none⟩, some ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5217.kimlik = ⟨.kanun, 5217, none⟩ ∧
    n_kanun_5217.hukumDurumu ⟨⟨.gecici, 1, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m344 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 344, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m344_khk_375_ek24 :
    cbk_4_m344.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 344, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m344.yer.yol gun = .yururlukte ∧
    cbk_4_m344.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m350 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 350, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m350_khk_375_ek25 :
    cbk_4_m350.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 350, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m350.yer.yol gun = .yururlukte ∧
    cbk_4_m350.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m350_khk_375_ek26 :
    cbk_4_m350.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 350, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m350.yer.yol gun = .yururlukte ∧
    cbk_4_m350.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m356 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 356, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m356_khk_375_ek26 :
    cbk_4_m356.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 356, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m356.yer.yol gun = .yururlukte ∧
    cbk_4_m356.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m357 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 357, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m357_khk_375_ek25 :
    cbk_4_m357.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 357, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m357.yer.yol gun = .yururlukte ∧
    cbk_4_m357.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m383 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 383, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m383_khk_375_ek26 :
    cbk_4_m383.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 383, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m383.yer.yol gun = .yururlukte ∧
    cbk_4_m383.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m383_khk_375_ek31 :
    cbk_4_m383.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 383, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m383.yer.yol gun = .yururlukte ∧
    cbk_4_m383.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 31, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m428 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 428, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m428_khk_375_ek24 :
    cbk_4_m428.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m428.yer.yol gun = .yururlukte ∧
    cbk_4_m428.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m445 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 445, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m445_khk_375_ek26 :
    cbk_4_m445.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 445, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m445.yer.yol gun = .yururlukte ∧
    cbk_4_m445.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m466 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 466, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m466_khk_375_ek28 :
    cbk_4_m466.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 466, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m466.yer.yol gun = .yururlukte ∧
    cbk_4_m466.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 28, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m467 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 467, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m467_khk_375_ek25 :
    cbk_4_m467.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 467, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m467.yer.yol gun = .yururlukte ∧
    cbk_4_m467.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m476 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 476, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m476_khk_375_ek25 :
    cbk_4_m476.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 476, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m476.yer.yol gun = .yururlukte ∧
    cbk_4_m476.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m484 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 484, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m484_kanun_5436_m15 :
    cbk_4_m484.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 484, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m484.yer.yol gun = .yururlukte ∧
    cbk_4_m484.atifVar ⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5436.kimlik = ⟨.kanun, 5436, none⟩ ∧
    n_kanun_5436.hukumDurumu ⟨⟨.madde, 15, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m486 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 486, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m486_khk_375_ek24 :
    cbk_4_m486.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 486, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m486.yer.yol gun = .yururlukte ∧
    cbk_4_m486.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m502 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 502, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 27, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m502_khk_375_ek25 :
    cbk_4_m502.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 502, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m502.yer.yol gun = .yururlukte ∧
    cbk_4_m502.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m502_khk_375_ek27 :
    cbk_4_m502.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 502, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m502.yer.yol gun = .yururlukte ∧
    cbk_4_m502.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 27, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 27, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m519 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 519, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m519_khk_375_ek26 :
    cbk_4_m519.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 519, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m519.yer.yol gun = .yururlukte ∧
    cbk_4_m519.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m530 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 530, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m530_khk_375_ek25 :
    cbk_4_m530.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 530, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m530.yer.yol gun = .yururlukte ∧
    cbk_4_m530.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m530_khk_375_ek26 :
    cbk_4_m530.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 530, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m530.yer.yol gun = .yururlukte ∧
    cbk_4_m530.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m561 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 561, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 27, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m561_khk_375_ek25 :
    cbk_4_m561.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 561, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m561.yer.yol gun = .yururlukte ∧
    cbk_4_m561.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m561_khk_375_ek26 :
    cbk_4_m561.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 561, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m561.yer.yol gun = .yururlukte ∧
    cbk_4_m561.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m561_khk_375_ek27 :
    cbk_4_m561.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 561, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m561.yer.yol gun = .yururlukte ∧
    cbk_4_m561.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 27, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 27, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m561_khk_375_ek31 :
    cbk_4_m561.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 561, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m561.yer.yol gun = .yururlukte ∧
    cbk_4_m561.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 31, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m562 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 562, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m562_khk_375_ek23 :
    cbk_4_m562.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 562, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m562.yer.yol gun = .yururlukte ∧
    cbk_4_m562.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 23, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m562_khk_375_ek24 :
    cbk_4_m562.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 562, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m562.yer.yol gun = .yururlukte ∧
    cbk_4_m562.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m592 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 592, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m592_khk_375_ek28 :
    cbk_4_m592.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 592, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m592.yer.yol gun = .yururlukte ∧
    cbk_4_m592.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 28, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m604 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 604, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m604_kanun_5436_m15 :
    cbk_4_m604.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 604, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m604.yer.yol gun = .yururlukte ∧
    cbk_4_m604.atifVar ⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5436.kimlik = ⟨.kanun, 5436, none⟩ ∧
    n_kanun_5436.hukumDurumu ⟨⟨.madde, 15, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m605 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 605, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m605_khk_375_ek25 :
    cbk_4_m605.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 605, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m605.yer.yol gun = .yururlukte ∧
    cbk_4_m605.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m609 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 609, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m609_khk_375_ek26 :
    cbk_4_m609.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 609, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m609.yer.yol gun = .yururlukte ∧
    cbk_4_m609.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m610h1 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 610, 1⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m610h1_khk_375_ek24 :
    cbk_4_m610h1.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 610, 1⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m610h1.yer.yol gun = .yururlukte ∧
    cbk_4_m610h1.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m611 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 611, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m611_khk_375_ek25 :
    cbk_4_m611.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 611, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m611.yer.yol gun = .yururlukte ∧
    cbk_4_m611.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m614 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 614, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5429, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m614_kanun_5429_m49 :
    cbk_4_m614.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 614, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m614.yer.yol gun = .yururlukte ∧
    cbk_4_m614.atifVar ⟨⟨.kanun, 5429, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5429.kimlik = ⟨.kanun, 5429, none⟩ ∧
    n_kanun_5429.hukumDurumu ⟨⟨.madde, 49, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m623 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 623, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4447, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m623_kanun_4447_ek2 :
    cbk_4_m623.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 623, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m623.yer.yol gun = .yururlukte ∧
    cbk_4_m623.atifVar ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_4447.kimlik = ⟨.kanun, 4447, none⟩ ∧
    n_kanun_4447.hukumDurumu ⟨⟨.ek, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m636 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 636, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m636_kanun_5436_m15 :
    cbk_4_m636.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 636, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m636.yer.yol gun = .yururlukte ∧
    cbk_4_m636.atifVar ⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5436.kimlik = ⟨.kanun, 5436, none⟩ ∧
    n_kanun_5436.hukumDurumu ⟨⟨.madde, 15, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m637 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 637, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m637_khk_375_ek23 :
    cbk_4_m637.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 637, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m637.yer.yol gun = .yururlukte ∧
    cbk_4_m637.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 23, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m661 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 661, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m661_khk_375_ek24 :
    cbk_4_m661.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 661, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m661.yer.yol gun = .yururlukte ∧
    cbk_4_m661.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m662 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 662, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m662_khk_375_ek26 :
    cbk_4_m662.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 662, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m662.yer.yol gun = .yururlukte ∧
    cbk_4_m662.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m673 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 673, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m673_khk_375_ek26 :
    cbk_4_m673.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 673, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m673.yer.yol gun = .yururlukte ∧
    cbk_4_m673.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m673_khk_375_ek28 :
    cbk_4_m673.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 673, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m673.yer.yol gun = .yururlukte ∧
    cbk_4_m673.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 28, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m674 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 674, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m674_khk_375_ek25 :
    cbk_4_m674.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 674, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m674.yer.yol gun = .yururlukte ∧
    cbk_4_m674.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m687 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 687, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 27, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m687_khk_375_ek24 :
    cbk_4_m687.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 687, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m687.yer.yol gun = .yururlukte ∧
    cbk_4_m687.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m687_khk_375_ek25 :
    cbk_4_m687.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 687, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m687.yer.yol gun = .yururlukte ∧
    cbk_4_m687.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m687_khk_375_ek26 :
    cbk_4_m687.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 687, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m687.yer.yol gun = .yururlukte ∧
    cbk_4_m687.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m687_khk_375_ek27 :
    cbk_4_m687.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 687, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m687.yer.yol gun = .yururlukte ∧
    cbk_4_m687.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 27, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 27, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m721 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 721, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m721_khk_375_ek24 :
    cbk_4_m721.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 721, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m721.yer.yol gun = .yururlukte ∧
    cbk_4_m721.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m726 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 726, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m726_kanun_5436_m15 :
    cbk_4_m726.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 726, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m726.yer.yol gun = .yururlukte ∧
    cbk_4_m726.atifVar ⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5436.kimlik = ⟨.kanun, 5436, none⟩ ∧
    n_kanun_5436.hukumDurumu ⟨⟨.madde, 15, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m748 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 748, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m748_khk_375_ek26 :
    cbk_4_m748.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 748, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m748.yer.yol gun = .yururlukte ∧
    cbk_4_m748.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m749 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 749, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m749_khk_375_ek25 :
    cbk_4_m749.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 749, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m749.yer.yol gun = .yururlukte ∧
    cbk_4_m749.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m772h3 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 3⟩, none, none⟩⟩, [⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m772h3_kanun_3213_m2 :
    cbk_4_m772h3.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 3⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m772h3.yer.yol gun = .yururlukte ∧
    cbk_4_m772h3.atifVar ⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_3213.kimlik = ⟨.kanun, 3213, none⟩ ∧
    n_kanun_3213.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m772h4 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 4⟩, none, none⟩⟩, [⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m772h4_kanun_3213_m2 :
    cbk_4_m772h4.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 4⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m772h4.yer.yol gun = .yururlukte ∧
    cbk_4_m772h4.atifVar ⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_3213.kimlik = ⟨.kanun, 3213, none⟩ ∧
    n_kanun_3213.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m772h5 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 5⟩, none, none⟩⟩, [⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m772h5_kanun_3213_m2 :
    cbk_4_m772h5.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 5⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m772h5.yer.yol gun = .yururlukte ∧
    cbk_4_m772h5.atifVar ⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_3213.kimlik = ⟨.kanun, 3213, none⟩ ∧
    n_kanun_3213.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m772h6 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 6⟩, none, none⟩⟩, [⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m772h6_kanun_3213_m2 :
    cbk_4_m772h6.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 6⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m772h6.yer.yol gun = .yururlukte ∧
    cbk_4_m772h6.atifVar ⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_3213.kimlik = ⟨.kanun, 3213, none⟩ ∧
    n_kanun_3213.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m772h7 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 7⟩, none, none⟩⟩, [⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m772h7_kanun_3213_m2 :
    cbk_4_m772h7.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 7⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m772h7.yer.yol gun = .yururlukte ∧
    cbk_4_m772h7.atifVar ⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_3213.kimlik = ⟨.kanun, 3213, none⟩ ∧
    n_kanun_3213.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m772h14 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 14⟩, none, none⟩⟩, [⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m772h14_kanun_3213_m2 :
    cbk_4_m772h14.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 772, 14⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m772h14.yer.yol gun = .yururlukte ∧
    cbk_4_m772h14.atifVar ⟨⟨.kanun, 3213, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_3213.kimlik = ⟨.kanun, 3213, none⟩ ∧
    n_kanun_3213.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m774 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 774, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m774_kanun_5436_m15 :
    cbk_4_m774.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 774, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m774.yer.yol gun = .yururlukte ∧
    cbk_4_m774.atifVar ⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5436.kimlik = ⟨.kanun, 5436, none⟩ ∧
    n_kanun_5436.hukumDurumu ⟨⟨.madde, 15, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m782 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 782, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m782_khk_375_ek24 :
    cbk_4_m782.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 782, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m782.yer.yol gun = .yururlukte ∧
    cbk_4_m782.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m782_khk_375_ek26 :
    cbk_4_m782.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 782, 0⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m782.yer.yol gun = .yururlukte ∧
    cbk_4_m782.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m792h10 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 792, 10⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m792h10_khk_375_ek25 :
    cbk_4_m792h10.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 792, 10⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m792h10.yer.yol gun = .yururlukte ∧
    cbk_4_m792h10.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_4_m792h10_khk_375_ek26 :
    cbk_4_m792h10.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 792, 10⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m792h10.yer.yol gun = .yururlukte ∧
    cbk_4_m792h10.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_4_m792h29 : KaynakHukum := ⟨⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 792, 29⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩]⟩
theorem cbk_4_m792h29_khk_375_ek24 :
    cbk_4_m792h29.yer = ⟨⟨.cbk, 4, some 5⟩, ⟨⟨.madde, 792, 29⟩, none, none⟩⟩ ∧ n_cbk_4.hukumDurumu cbk_4_m792h29.yer.yol gun = .yururlukte ∧
    cbk_4_m792h29.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 24, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_5_m23 : KaynakHukum := ⟨⟨⟨.cbk, 5, some 5⟩, ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 14, 0⟩, none, none⟩⟩]⟩
theorem cbk_5_m23_khk_375_ek14 :
    cbk_5_m23.yer = ⟨⟨.cbk, 5, some 5⟩, ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ ∧ n_cbk_5.hukumDurumu cbk_5_m23.yer.yol gun = .yururlukte ∧
    cbk_5_m23.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 14, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 14, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_6_m16 : KaynakHukum := ⟨⟨⟨.cbk, 6, some 5⟩, ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩
theorem cbk_6_m16_kanun_5436_m15 :
    cbk_6_m16.yer = ⟨⟨.cbk, 6, some 5⟩, ⟨⟨.madde, 16, 0⟩, none, none⟩⟩ ∧ n_cbk_6.hukumDurumu cbk_6_m16.yer.yol gun = .yururlukte ∧
    cbk_6_m16.atifVar ⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5436.kimlik = ⟨.kanun, 5436, none⟩ ∧
    n_kanun_5436.hukumDurumu ⟨⟨.madde, 15, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_6_m27 : KaynakHukum := ⟨⟨⟨.cbk, 6, some 5⟩, ⟨⟨.madde, 27, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_6_m27_khk_375_ek26 :
    cbk_6_m27.yer = ⟨⟨.cbk, 6, some 5⟩, ⟨⟨.madde, 27, 0⟩, none, none⟩⟩ ∧ n_cbk_6.hukumDurumu cbk_6_m27.yer.yol gun = .yururlukte ∧
    cbk_6_m27.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_6_m28 : KaynakHukum := ⟨⟨⟨.cbk, 6, some 5⟩, ⟨⟨.madde, 28, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 124, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_6_m28_kanun_926_m124 :
    cbk_6_m28.yer = ⟨⟨.cbk, 6, some 5⟩, ⟨⟨.madde, 28, 0⟩, none, none⟩⟩ ∧ n_cbk_6.hukumDurumu cbk_6_m28.yer.yol gun = .yururlukte ∧
    cbk_6_m28.atifVar ⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 124, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_926.kimlik = ⟨.kanun, 926, none⟩ ∧
    n_kanun_926.hukumDurumu ⟨⟨.madde, 124, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_6_m28_khk_375_ek25 :
    cbk_6_m28.yer = ⟨⟨.cbk, 6, some 5⟩, ⟨⟨.madde, 28, 0⟩, none, none⟩⟩ ∧ n_cbk_6.hukumDurumu cbk_6_m28.yer.yol gun = .yururlukte ∧
    cbk_6_m28.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_7_m8 : KaynakHukum := ⟨⟨⟨.cbk, 7, some 5⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_7_m8_khk_375_ek25 :
    cbk_7_m8.yer = ⟨⟨.cbk, 7, some 5⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ ∧ n_cbk_7.hukumDurumu cbk_7_m8.yer.yol gun = .yururlukte ∧
    cbk_7_m8.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_7_m8_khk_375_ek26 :
    cbk_7_m8.yer = ⟨⟨.cbk, 7, some 5⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ ∧ n_cbk_7.hukumDurumu cbk_7_m8.yer.yol gun = .yururlukte ∧
    cbk_7_m8.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_11_m25 : KaynakHukum := ⟨⟨⟨.cbk, 11, some 5⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_11_m25_khk_375_ek26 :
    cbk_11_m25.yer = ⟨⟨.cbk, 11, some 5⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ ∧ n_cbk_11.hukumDurumu cbk_11_m25.yer.yol gun = .yururlukte ∧
    cbk_11_m25.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_12_gec1 : KaynakHukum := ⟨⟨⟨.cbk, 12, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.gecici, 23, 0⟩, none, none⟩⟩]⟩
theorem cbk_12_gec1_khk_375_gec23 :
    cbk_12_gec1.yer = ⟨⟨.cbk, 12, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩ ∧ n_cbk_12.hukumDurumu cbk_12_gec1.yer.yol gun = .yururlukte ∧
    cbk_12_gec1.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.gecici, 23, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.gecici, 23, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_13_m11 : KaynakHukum := ⟨⟨⟨.cbk, 13, some 5⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩
theorem cbk_13_m11_kanun_5436_m15 :
    cbk_13_m11.yer = ⟨⟨.cbk, 13, some 5⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ ∧ n_cbk_13.hukumDurumu cbk_13_m11.yer.yol gun = .yururlukte ∧
    cbk_13_m11.atifVar ⟨⟨.kanun, 5436, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5436.kimlik = ⟨.kanun, 5436, none⟩ ∧
    n_kanun_5436.hukumDurumu ⟨⟨.madde, 15, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_13_m20 : KaynakHukum := ⟨⟨⟨.cbk, 13, some 5⟩, ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_13_m20_khk_375_ek26 :
    cbk_13_m20.yer = ⟨⟨.cbk, 13, some 5⟩, ⟨⟨.madde, 20, 0⟩, none, none⟩⟩ ∧ n_cbk_13.hukumDurumu cbk_13_m20.yer.yol gun = .yururlukte ∧
    cbk_13_m20.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_13_m25 : KaynakHukum := ⟨⟨⟨.cbk, 13, some 5⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_13_m25_khk_375_ek25 :
    cbk_13_m25.yer = ⟨⟨.cbk, 13, some 5⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ ∧ n_cbk_13.hukumDurumu cbk_13_m25.yer.yol gun = .yururlukte ∧
    cbk_13_m25.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_14_m21 : KaynakHukum := ⟨⟨⟨.cbk, 14, some 5⟩, ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_14_m21_khk_375_ek26 :
    cbk_14_m21.yer = ⟨⟨.cbk, 14, some 5⟩, ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ ∧ n_cbk_14.hukumDurumu cbk_14_m21.yer.yol gun = .yururlukte ∧
    cbk_14_m21.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_23_m10 : KaynakHukum := ⟨⟨⟨.cbk, 23, some 5⟩, ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_23_m10_khk_375_ek25 :
    cbk_23_m10.yer = ⟨⟨.cbk, 23, some 5⟩, ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ ∧ n_cbk_23.hukumDurumu cbk_23_m10.yer.yol gun = .yururlukte ∧
    cbk_23_m10.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_25_m1 : KaynakHukum := ⟨⟨⟨.cbk, 25, some 5⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_25_m1_khk_375_ek26 :
    cbk_25_m1.yer = ⟨⟨.cbk, 25, some 5⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩ ∧ n_cbk_25.hukumDurumu cbk_25_m1.yer.yol gun = .yururlukte ∧
    cbk_25_m1.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_34_gec1 : KaynakHukum := ⟨⟨⟨.cbk, 34, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 2, some 5⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.cbk, 2, some 5⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩]⟩
theorem cbk_34_gec1_cbk_2_m8 :
    cbk_34_gec1.yer = ⟨⟨.cbk, 34, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩ ∧ n_cbk_34.hukumDurumu cbk_34_gec1.yer.yol gun = .yururlukte ∧
    cbk_34_gec1.atifVar ⟨⟨.cbk, 2, some 5⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    n_cbk_2.kimlik = ⟨.cbk, 2, some 5⟩ ∧
    n_cbk_2.hukumDurumu ⟨⟨.madde, 8, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_34_gec1_cbk_2_m11 :
    cbk_34_gec1.yer = ⟨⟨.cbk, 34, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩ ∧ n_cbk_34.hukumDurumu cbk_34_gec1.yer.yol gun = .yururlukte ∧
    cbk_34_gec1.atifVar ⟨⟨.cbk, 2, some 5⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ = true ∧
    n_cbk_2.kimlik = ⟨.cbk, 2, some 5⟩ ∧
    n_cbk_2.hukumDurumu ⟨⟨.madde, 11, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_34_m9 : KaynakHukum := ⟨⟨⟨.cbk, 34, some 5⟩, ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩]⟩
theorem cbk_34_m9_khk_375_ek25 :
    cbk_34_m9.yer = ⟨⟨.cbk, 34, some 5⟩, ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ ∧ n_cbk_34.hukumDurumu cbk_34_m9.yer.yol gun = .yururlukte ∧
    cbk_34_m9.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_38_gec1 : KaynakHukum := ⟨⟨⟨.cbk, 38, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩
theorem cbk_38_gec1_kanun_7174_m5 :
    cbk_38_gec1.yer = ⟨⟨.cbk, 38, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩ ∧ n_cbk_38.hukumDurumu cbk_38_gec1.yer.yol gun = .yururlukte ∧
    cbk_38_gec1.atifVar ⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_7174.kimlik = ⟨.kanun, 7174, none⟩ ∧
    n_kanun_7174.hukumDurumu ⟨⟨.madde, 5, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_38_m2 : KaynakHukum := ⟨⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩
theorem cbk_38_m2_kanun_7174_m2 :
    cbk_38_m2.yer = ⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ ∧ n_cbk_38.hukumDurumu cbk_38_m2.yer.yol gun = .yururlukte ∧
    cbk_38_m2.atifVar ⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_7174.kimlik = ⟨.kanun, 7174, none⟩ ∧
    n_kanun_7174.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_38_m2_kanun_7174_m5 :
    cbk_38_m2.yer = ⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ ∧ n_cbk_38.hukumDurumu cbk_38_m2.yer.yol gun = .yururlukte ∧
    cbk_38_m2.atifVar ⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_7174.kimlik = ⟨.kanun, 7174, none⟩ ∧
    n_kanun_7174.hukumDurumu ⟨⟨.madde, 5, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_38_m4 : KaynakHukum := ⟨⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩
theorem cbk_38_m4_kanun_7174_m8 :
    cbk_38_m4.yer = ⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ ∧ n_cbk_38.hukumDurumu cbk_38_m4.yer.yol gun = .yururlukte ∧
    cbk_38_m4.atifVar ⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_7174.kimlik = ⟨.kanun, 7174, none⟩ ∧
    n_kanun_7174.hukumDurumu ⟨⟨.madde, 8, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_38_m6 : KaynakHukum := ⟨⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩
theorem cbk_38_m6_kanun_7174_m8 :
    cbk_38_m6.yer = ⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ ∧ n_cbk_38.hukumDurumu cbk_38_m6.yer.yol gun = .yururlukte ∧
    cbk_38_m6.atifVar ⟨⟨.kanun, 7174, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_7174.kimlik = ⟨.kanun, 7174, none⟩ ∧
    n_kanun_7174.hukumDurumu ⟨⟨.madde, 8, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_38_m7 : KaynakHukum := ⟨⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩]⟩
theorem cbk_38_m7_khk_375_ek25 :
    cbk_38_m7.yer = ⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ ∧ n_cbk_38.hukumDurumu cbk_38_m7.yer.yol gun = .yururlukte ∧
    cbk_38_m7.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_38_m7_khk_375_ek28 :
    cbk_38_m7.yer = ⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ ∧ n_cbk_38.hukumDurumu cbk_38_m7.yer.yol gun = .yururlukte ∧
    cbk_38_m7.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 28, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_38_m7_khk_375_ek31 :
    cbk_38_m7.yer = ⟨⟨.cbk, 38, some 5⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ ∧ n_cbk_38.hukumDurumu cbk_38_m7.yer.yol gun = .yururlukte ∧
    cbk_38_m7.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 31, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_47_m14 : KaynakHukum := ⟨⟨⟨.cbk, 47, some 5⟩, ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩]⟩
theorem cbk_47_m14_khk_375_ek26 :
    cbk_47_m14.yer = ⟨⟨.cbk, 47, some 5⟩, ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ ∧ n_cbk_47.hukumDurumu cbk_47_m14.yer.yol gun = .yururlukte ∧
    cbk_47_m14.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 26, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 26, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_49_m11 : KaynakHukum := ⟨⟨⟨.cbk, 49, some 5⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩]⟩
theorem cbk_49_m11_khk_375_ek23 :
    cbk_49_m11.yer = ⟨⟨.cbk, 49, some 5⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ ∧ n_cbk_49.hukumDurumu cbk_49_m11.yer.yol gun = .yururlukte ∧
    cbk_49_m11.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 23, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 23, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_63_gec1 : KaynakHukum := ⟨⟨⟨.cbk, 63, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 2, some 5⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩]⟩
theorem cbk_63_gec1_cbk_2_m11 :
    cbk_63_gec1.yer = ⟨⟨.cbk, 63, some 5⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩ ∧ n_cbk_63.hukumDurumu cbk_63_gec1.yer.yol gun = .yururlukte ∧
    cbk_63_gec1.atifVar ⟨⟨.cbk, 2, some 5⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ = true ∧
    n_cbk_2.kimlik = ⟨.cbk, 2, some 5⟩ ∧
    n_cbk_2.hukumDurumu ⟨⟨.madde, 11, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_63_m11 : KaynakHukum := ⟨⟨⟨.cbk, 63, some 5⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5271, none⟩, some ⟨⟨.madde, 236, 0⟩, none, none⟩⟩]⟩
theorem cbk_63_m11_kanun_5271_m236 :
    cbk_63_m11.yer = ⟨⟨.cbk, 63, some 5⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ ∧ n_cbk_63.hukumDurumu cbk_63_m11.yer.yol gun = .yururlukte ∧
    cbk_63_m11.atifVar ⟨⟨.kanun, 5271, none⟩, some ⟨⟨.madde, 236, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5271.kimlik = ⟨.kanun, 5271, none⟩ ∧
    n_kanun_5271.hukumDurumu ⟨⟨.madde, 236, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_117_m6 : KaynakHukum := ⟨⟨⟨.cbk, 117, some 5⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 7432, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩]⟩
theorem cbk_117_m6_kanun_7432_m9 :
    cbk_117_m6.yer = ⟨⟨.cbk, 117, some 5⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ ∧ n_cbk_117.hukumDurumu cbk_117_m6.yer.yol gun = .yururlukte ∧
    cbk_117_m6.atifVar ⟨⟨.kanun, 7432, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_7432.kimlik = ⟨.kanun, 7432, none⟩ ∧
    n_kanun_7432.hukumDurumu ⟨⟨.madde, 9, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_117_m7 : KaynakHukum := ⟨⟨⟨.cbk, 117, some 5⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩]⟩
theorem cbk_117_m7_khk_375_ek25 :
    cbk_117_m7.yer = ⟨⟨.cbk, 117, some 5⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ ∧ n_cbk_117.hukumDurumu cbk_117_m7.yer.yol gun = .yururlukte ∧
    cbk_117_m7.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 25, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 25, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_117_m7_khk_375_ek28 :
    cbk_117_m7.yer = ⟨⟨.cbk, 117, some 5⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ ∧ n_cbk_117.hukumDurumu cbk_117_m7.yer.yol gun = .yururlukte ∧
    cbk_117_m7.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 28, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 28, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_117_m7_khk_375_ek31 :
    cbk_117_m7.yer = ⟨⟨.cbk, 117, some 5⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ ∧ n_cbk_117.hukumDurumu cbk_117_m7.yer.yol gun = .yururlukte ∧
    cbk_117_m7.atifVar ⟨⟨.khk, 375, some 5⟩, some ⟨⟨.ek, 31, 0⟩, none, none⟩⟩ = true ∧
    n_khk_375.kimlik = ⟨.khk, 375, some 5⟩ ∧
    n_khk_375.hukumDurumu ⟨⟨.ek, 31, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_120_m4 : KaynakHukum := ⟨⟨⟨.cbk, 120, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5271, none⟩, some ⟨⟨.madde, 108, 0⟩, none, none⟩⟩]⟩
theorem cbk_120_m4_kanun_5271_m108 :
    cbk_120_m4.yer = ⟨⟨.cbk, 120, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ ∧ n_cbk_120.hukumDurumu cbk_120_m4.yer.yol gun = .yururlukte ∧
    cbk_120_m4.atifVar ⟨⟨.kanun, 5271, none⟩, some ⟨⟨.madde, 108, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5271.kimlik = ⟨.kanun, 5271, none⟩ ∧
    n_kanun_5271.hukumDurumu ⟨⟨.madde, 108, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_125_m3 : KaynakHukum := ⟨⟨⟨.cbk, 125, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩]⟩
theorem cbk_125_m3_kanun_4857_m39 :
    cbk_125_m3.yer = ⟨⟨.cbk, 125, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ ∧ n_cbk_125.hukumDurumu cbk_125_m3.yer.yol gun = .yururlukte ∧
    cbk_125_m3.atifVar ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_4857.kimlik = ⟨.kanun, 4857, none⟩ ∧
    n_kanun_4857.hukumDurumu ⟨⟨.madde, 39, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_125_m4 : KaynakHukum := ⟨⟨⟨.cbk, 125, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4447, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.madde, 50, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.madde, 51, 0⟩, none, none⟩⟩]⟩
theorem cbk_125_m4_kanun_4447_ek2 :
    cbk_125_m4.yer = ⟨⟨.cbk, 125, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ ∧ n_cbk_125.hukumDurumu cbk_125_m4.yer.yol gun = .yururlukte ∧
    cbk_125_m4.atifVar ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_4447.kimlik = ⟨.kanun, 4447, none⟩ ∧
    n_kanun_4447.hukumDurumu ⟨⟨.ek, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_125_m4_kanun_4447_m50 :
    cbk_125_m4.yer = ⟨⟨.cbk, 125, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ ∧ n_cbk_125.hukumDurumu cbk_125_m4.yer.yol gun = .yururlukte ∧
    cbk_125_m4.atifVar ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.madde, 50, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_4447.kimlik = ⟨.kanun, 4447, none⟩ ∧
    n_kanun_4447.hukumDurumu ⟨⟨.madde, 50, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_125_m4_kanun_4447_m51 :
    cbk_125_m4.yer = ⟨⟨.cbk, 125, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ ∧ n_cbk_125.hukumDurumu cbk_125_m4.yer.yol gun = .yururlukte ∧
    cbk_125_m4.atifVar ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.madde, 51, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_4447.kimlik = ⟨.kanun, 4447, none⟩ ∧
    n_kanun_4447.hukumDurumu ⟨⟨.madde, 51, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_125_m5 : KaynakHukum := ⟨⟨⟨.cbk, 125, some 5⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩]⟩
theorem cbk_125_m5_kanun_4857_m38 :
    cbk_125_m5.yer = ⟨⟨.cbk, 125, some 5⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ ∧ n_cbk_125.hukumDurumu cbk_125_m5.yer.yol gun = .yururlukte ∧
    cbk_125_m5.atifVar ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_4857.kimlik = ⟨.kanun, 4857, none⟩ ∧
    n_kanun_4857.hukumDurumu ⟨⟨.madde, 38, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_126_m2 : KaynakHukum := ⟨⟨⟨.cbk, 126, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2942, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.ek, 16, 0⟩, none, none⟩⟩]⟩
theorem cbk_126_m2_kanun_2942_m30 :
    cbk_126_m2.yer = ⟨⟨.cbk, 126, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ ∧ n_cbk_126.hukumDurumu cbk_126_m2.yer.yol gun = .yururlukte ∧
    cbk_126_m2.atifVar ⟨⟨.kanun, 2942, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_2942.kimlik = ⟨.kanun, 2942, none⟩ ∧
    n_kanun_2942.hukumDurumu ⟨⟨.madde, 30, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
theorem cbk_126_m2_kanun_6831_ek16 :
    cbk_126_m2.yer = ⟨⟨.cbk, 126, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ ∧ n_cbk_126.hukumDurumu cbk_126_m2.yer.yol gun = .yururlukte ∧
    cbk_126_m2.atifVar ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.ek, 16, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_6831.kimlik = ⟨.kanun, 6831, none⟩ ∧
    n_kanun_6831.hukumDurumu ⟨⟨.ek, 16, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_127_m2 : KaynakHukum := ⟨⟨⟨.cbk, 127, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 120, some 5⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩
theorem cbk_127_m2_cbk_120_m2 :
    cbk_127_m2.yer = ⟨⟨.cbk, 127, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ ∧ n_cbk_127.hukumDurumu cbk_127_m2.yer.yol gun = .yururlukte ∧
    cbk_127_m2.atifVar ⟨⟨.cbk, 120, some 5⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    n_cbk_120.kimlik = ⟨.cbk, 120, some 5⟩ ∧
    n_cbk_120.hukumDurumu ⟨⟨.madde, 2, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_127_m5 : KaynakHukum := ⟨⟨⟨.cbk, 127, some 5⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4734, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩]⟩
theorem cbk_127_m5_kanun_4734_m22 :
    cbk_127_m5.yer = ⟨⟨.cbk, 127, some 5⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ ∧ n_cbk_127.hukumDurumu cbk_127_m5.yer.yol gun = .yururlukte ∧
    cbk_127_m5.atifVar ⟨⟨.kanun, 4734, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_4734.kimlik = ⟨.kanun, 4734, none⟩ ∧
    n_kanun_4734.hukumDurumu ⟨⟨.madde, 22, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_130_m2 : KaynakHukum := ⟨⟨⟨.cbk, 130, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2828, none⟩, some ⟨⟨.ek, 10, 0⟩, none, none⟩⟩]⟩
theorem cbk_130_m2_kanun_2828_ek10 :
    cbk_130_m2.yer = ⟨⟨.cbk, 130, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ ∧ n_cbk_130.hukumDurumu cbk_130_m2.yer.yol gun = .yururlukte ∧
    cbk_130_m2.atifVar ⟨⟨.kanun, 2828, none⟩, some ⟨⟨.ek, 10, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_2828.kimlik = ⟨.kanun, 2828, none⟩ ∧
    n_kanun_2828.hukumDurumu ⟨⟨.ek, 10, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_131_m5 : KaynakHukum := ⟨⟨⟨.cbk, 131, some 5⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5580, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩]⟩
theorem cbk_131_m5_kanun_5580_m7 :
    cbk_131_m5.yer = ⟨⟨.cbk, 131, some 5⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ ∧ n_cbk_131.hukumDurumu cbk_131_m5.yer.yol gun = .yururlukte ∧
    cbk_131_m5.atifVar ⟨⟨.kanun, 5580, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5580.kimlik = ⟨.kanun, 5580, none⟩ ∧
    n_kanun_5580.hukumDurumu ⟨⟨.madde, 7, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_136_m2 : KaynakHukum := ⟨⟨⟨.cbk, 136, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2942, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩]⟩
theorem cbk_136_m2_kanun_2942_m30 :
    cbk_136_m2.yer = ⟨⟨.cbk, 136, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ ∧ n_cbk_136.hukumDurumu cbk_136_m2.yer.yol gun = .yururlukte ∧
    cbk_136_m2.atifVar ⟨⟨.kanun, 2942, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_2942.kimlik = ⟨.kanun, 2942, none⟩ ∧
    n_kanun_2942.hukumDurumu ⟨⟨.madde, 30, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_138_m4 : KaynakHukum := ⟨⟨⟨.cbk, 138, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5746, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩
theorem cbk_138_m4_kanun_5746_m3 :
    cbk_138_m4.yer = ⟨⟨.cbk, 138, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ ∧ n_cbk_138.hukumDurumu cbk_138_m4.yer.yol gun = .yururlukte ∧
    cbk_138_m4.atifVar ⟨⟨.kanun, 5746, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_5746.kimlik = ⟨.kanun, 5746, none⟩ ∧
    n_kanun_5746.hukumDurumu ⟨⟨.madde, 3, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
def cbk_140_m2 : KaynakHukum := ⟨⟨⟨.cbk, 140, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 213, none⟩, some ⟨⟨.madde, 267, 0⟩, none, none⟩⟩]⟩
theorem cbk_140_m2_kanun_213_m267 :
    cbk_140_m2.yer = ⟨⟨.cbk, 140, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ ∧ n_cbk_140.hukumDurumu cbk_140_m2.yer.yol gun = .yururlukte ∧
    cbk_140_m2.atifVar ⟨⟨.kanun, 213, none⟩, some ⟨⟨.madde, 267, 0⟩, none, none⟩⟩ = true ∧
    n_kanun_213.kimlik = ⟨.kanun, 213, none⟩ ∧
    n_kanun_213.hukumDurumu ⟨⟨.madde, 267, 0⟩, none, none⟩ gun = .yururlukte := by decide +kernel
end Mevzuat.Hukuk.Cbk
