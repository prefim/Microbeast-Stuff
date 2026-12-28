def header(led,scr):
    assert len(led)<=24 and len(scr)<=60
    return "TUNEH:\tDB\t'BT1'\n\tJMP\tTENTRY\n\tDB\t'%s'\n\tDB\t0,0\n\tDB\t'%s',0\n"%(led.center(24),scr)
