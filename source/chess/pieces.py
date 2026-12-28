"""The pieces, 7 dots by 6, two dots to each character. # is the piece's own colour and + its shadow"""
P="""
.......|.......|..##+..|...#...|..##+..|.####+.
...#+..|..###+.|.##.#+.|.#.##+.|..##+..|.####+.
...#...|..##+..|..#.+..|..##+..|...#...|.####+.
.......|.#.#.+.|.####+.|..##+..|..##+..|.####+.
#..#..+|.#.#.+.|.####+.|..##+..|..##+..|.####+.
...#...|..###..|...#...|.####+.|..##+..|.####+.
""".split()
def cells(p):
    r=p.split('|'); v={'.':0,'#':1,'+':2}; assert len(r)==6 and all(len(x)==7 for x in r),p
    return [v[r[2*y][x]]*3+v[r[2*y+1][x]] for y in range(3) for x in range(7)]
def text(): return "; PAWN, KNIGHT, BISHOP, ROOK, QUEEN, KING. SEE pieces.py\nPICS:\n"+"".join("\tDB\t"+",".join(map(str,cells(p)))+"\n" for p in P)
