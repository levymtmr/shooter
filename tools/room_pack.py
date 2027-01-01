"""python3 tools/room_pack.py <folder containing Mint CC0 GLBs>"""
from district_pack import make

sizes = {
    'gaming-chair':(.99,1.63,.99),
    'fabric-recliner-chair':(1.12,1.21,1.16),
    'wooden-platform-bed':(2.4,1.24,3.12),
    'sliding-door-wardrobe':(1.99,2.44,.86),
    'oak-dining-table':(2.3,1.04,.85),
    'mini-fridge':(.98,1.23,1.15),
    'industrial-pipe-lamp':(.44,.82,.55),
    'desktop-computer-monitor':(.91,.68,.44),
    'mechanical-keyboard':(.68,.06,.33),
    'open-laptop-computer':(.7,.48,.49),
    'standing-desk':(1.75,.92,.84),
    'executive-leather-office-chair':(.87,1.33,.91)
}
for key,dims in sizes.items():
    make(key,dims)
