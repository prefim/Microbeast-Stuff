"""game.src and rt.asm with the MicroBeast's sound and LED display added"""
import re
NEW='''
def say(n):
    # ask for a sound, the most important one wins
    if n > fx:
        fx = n

def noises():
    # one short burst per frame, so the game never stops for a sound
    if fx:
        snd(fx)
        fx = 0
    elif lock and (tick & 3) == 0:
        snd(8)
    elif mt:
        beep(12 + (mt << 2), 500)
    elif jump:
        beep(20 + (jump << 2), 700)
    if jing and bt == 0:
        snd(jing)
        jing = 0

def paint():
    # while wreckage flies, the speaker rumbles in the gaps between characters
    # it gets deeper as the bits spread
    if bt:
        rumb(2 + ((14 - bt) >> 1))
    flush()
    rumb(0)

def brief(k):
    # flight messages, cut to 24 characters
    cap(0)
    if k == 1:
        pstr("   PIRATE DESTROYED!    ")
    elif k == 2:
        pstr("    ASTEROID CLEARED    ")
    elif k == 3:
        pstr("  HYPERDRIVE CHARGING   ")
    elif k == 4:
        pstr("  * LASER OVERHEATED *  ")
    elif k == 5:
        pstr("       * PAUSED *       ")
    elif k == 6:
        pstr("  SHIELDS DOWN! EVADE!  ")
    elif k == 7:
        pstr("   SLOW DOWN TO DOCK    ")
    elif k == 8:
        pstr("    LINE UP THE BAY     ")
    elif k == 9:
        pstr("      OUT OF RANGE      ")
    elif k == 10:
        pstr("     MISSILE AWAY!      ")
    elif k == 11:
        pstr("       NO TARGET        ")
    elif k == 12:
        pstr(" ABANDON SHIP?  Y = YES ")
    elif k == 13:
        pstr("     SHIPS NEARBY       ")
    elif k == 14:
        pstr("  COMPUTER NOT READY    ")
    elif k == 15:
        pstr("  BOUNTY! NOW GO DOCK   ")
    elif k == 16:
        pstr(" * THE RED SHRIKE HERE *")
    elif k == 17:
        pstr("   RED SHRIKE NO MORE   ")
    elif k == 18:
        pstr("       SOUND OFF        ")
    elif k == 19:
        pstr("       SOUND ON         ")
    elif k == 20:
        pstr("   SHIP LOST  KILLS ")
        a = kills
        if a > 99:
            a = 99
        num2(a)
        pstr("  ")
    elif k == 21:
        pstr("VOID 80  -  PRESS SPACE ")
    capx()
    ledgo()

def dials():
    # shield, energy, laser heat, kills and missiles
    if told and (told != 6 or tick & 4):
        brief(told)
        return
    cap(0)
    if lock and tick & 2:
        pstr(" ")
    else:
        pstr("S")
    lbar((fmul(shield, 10) + 63) >> 6, 5)
    pstr(" E")
    lbar((energy + 7) >> 3, 4)
    pstr(" L")
    lbar((fmul(heat, 6) + 32) >> 6, 3)
    pstr(" K")
    a = kills
    if a > 99:
        a = 99
    num2(a)
    pstr(" M")
    putch(48 + missiles)
    capx()
    ledgo()

def rush(f):
    # arrows race along the LED display
    cap(0)
    for i in range(24):
        if (i - f) & 3:
            putch(32)
        else:
            putch(62)
    capx()
    ledgo()
'''
def patch(s):
    def r(a,b,n=1):
        nonlocal s
        assert s.count(a)==n,(s.count(a),a); s=s.replace(a,b)
    r("def hurt(n):\n    flash = 1\n","def hurt(n):\n    flash = 1\n    say(5)\n")
    r("        foe = i + 1\n","        foe = i + 1\n        say(4)\n")
    r("        burst(qx, qy)\n    dead[i] = 50","        burst(qx, qy)\n    say(14)\n    dead[i] = 50")
    r("    earn(30 + (level << 3))\n    note = 40\n    told = 1\n","    earn(30 + (level << 3))\n    note = 40\n    told = 1\n    jing = 9\n")
    r("        told = 17\n        earn(1000)\n","        told = 17\n        jing = 10\n        earn(1000)\n")
    r("    zap = 1\n    b = -1\n","    zap = 1\n    say(1)\n    b = -1\n")
    r("            ene[b] = ene[b] - a\n","            ene[b] = ene[b] - a\n            say(2)\n")
    r("        missiles = missiles - 1\n        told = 10\n","        missiles = missiles - 1\n        told = 10\n        say(6)\n")
    r("                told = 4\n                note = 12\n","                told = 4\n                note = 12\n                say(3)\n")
    r("            told = 6\n            note = 10\n","            told = 6\n            note = 10\n            say(7)\n")
    r("        effects()\n        stars()\n        flush()\n        if heat > 1:","        effects()\n        stars()\n        paint()\n        noises()\n        if heat > 1:")
    r("        gauges()\n        if tick & 1:\n            scan()","        gauges()\n        if tick & 1:\n            scan()\n        else:\n            dials()")
    r("            steer(k)\n        # the buttons","            if k == 86:\n                mute = 1 - mute\n                told = 18 + (mute == 0)\n                note = 12\n            steer(k)\n        # the buttons")
    r("                words(12)\n","                words(12)\n                brief(12)\n"); r("                words(5)\n","                words(5)\n                brief(5)\n")
    # words 18 and 19 for the main screen
    r('        pstr("  THE RED SHRIKE IS NO MORE!  ")\n','        pstr("  THE RED SHRIKE IS NO MORE!  ")\n    if k == 18:\n        pstr("          SOUND OFF           ")\n    if k == 19:\n        pstr("          SOUND ON            ")\n')
    r("    burst(40, 17)\n    while bt:\n        clr()\n        effects()\n        stars()\n        flush()\n","    brief(20)\n    fx = 0\n    jing = 0\n    lock = 0\n    mt = 0\n    jump = 0\n    burst(40, 17)\n    while bt:\n        clr()\n        effects()\n        stars()\n        paint()\n        noises()\n    snd(11)\n")
    r("        flush()\n        outp(CHASE[f & 3])\n","        flush()\n        rush(f)\n        beep(90 - (f << 1), 900)\n")
    r("    jump = 0\n    docked = 0\n","    jump = 0\n    docked = 0\n    fx = 0\n    jing = 0\n")
    r("    for i in range(10):\n        star(i)\n    n = 0\n    while 1:","    for i in range(10):\n        star(i)\n    brief(21)\n    n = 0\n    while 1:")
    # money on the LED display wherever it shows on screen
    r('    num2(fuel)\n    pstr("/30")\n','    num2(fuel)\n    pstr("/30")\n    cap(0)\n    pstr("CR ")\n    num(cash)\n    pstr(" FUEL ")\n    num2(fuel)\n    pstr(" HOLD ")\n    num2(used)\n    capx()\n    ledgo()\n')
    r('    story(k)\n    pstr("\\x1b[K")\n','    story(k)\n    pstr("\\x1b[K")\n    cap(0)\n    pstr("                        ")\n    cap(0)\n    sysname(k)\n    cap(10)\n    pstr("NEEDS ")\n    num2(a)\n    pstr(" OF ")\n    num2(fuel)\n    capx()\n    ledgo()\n')
    # buying and selling
    r("            cash = cash - pr[c]\n","            cash = cash - pr[c]\n            snd(12)\n"); r("            earn(pr[c] - (pr[c] >> 4))\n","            earn(pr[c] - (pr[c] >> 4))\n            snd(13)\n")
    r("                cash = cash - a\n","                cash = cash - a\n                snd(12)\n")
    r("        paid = prize()\n","        paid = prize()\n        snd(9)\n"); r("        news = 2\n","        news = 2\n        snd(10)\n")
    r('    pstr("BOARD BUTTONS: LEFT RIGHT DIVE CLIMB SLOW FAST MISSILE FIRE")','    pstr("V                SOUND ON OR OFF")')
    i=s.index("def hurt(n):"); return s[:i]+NEW.lstrip()+"\n"+s[i:]
# note periods: microseconds per half wave / 12.5, less the overhead
T=lambda hz:max(4,round(1e6/hz/2/12.5-2))
nt=lambda hz,ms:(T(hz),0,ms*80,0)
SOUNDS=[[],
 [(10,1,650,0)],                         # 1 laser
 [(10,2,420,0),(5,1,330,1)],              # 2 laser hits
 [(150,0,900,1)],                         # 3 overheated
 [(46,-1,900,0)],                         # 4 somebody shoots at you
 [(20,5,1300,1)],                         # 5 you are hit
 [(8,1,700,1),(60,-1,1300,0)],            # 6 missile away
 [(30,0,700,0),(44,0,800,0)],            # 7 shields down
 [(26,0,420,0)],                          # 8 somebody has you in their sights
 [nt(1047,35),nt(1319,35),nt(1568,35),nt(2093,70)],   # 9 bounty
 [nt(784,90),nt(784,60),nt(784,60),nt(1047,120),nt(988,90),nt(1047,90),nt(1319,240)], # 10 fanfare
 [(20,1,16000,0),(200,0,6000,1)],         # 11 ship lost
 [nt(1319,20),nt(1760,35)],[nt(1760,20),nt(1319,35)],
 [(16,3,1900,1)]]  # 12 buy, 13 sell
def tables(fontfile):
    f=[int(x,16) for x in re.findall(r"\.dw\s+([0-9a-f]+)h",open(fontfile).read())][:64]
    o="SNDT:\n"+"".join("\tDW\tSD%d\n"%i for i in range(len(SOUNDS)))
    for i,p in enumerate(SOUNDS): o+="SD%d:\n"%i+"".join("\tDB\t%d,%d,%d,%d,%d\n"%(a,d&255,t&255,t>>8,n) for a,d,t,n in p)+"\tDB\t0\n"
    return o+"LFONT:\n"+"".join("\tDW\t"+",".join(map(str,f[i:i+8]))+"\n" for i in range(0,64,8))
GL="fx jing mute".split()
B1X=dict(rumb="RUMB",snd="SND",cap="CAP"); B2X=dict(beep="BEEP",buzz="BUZZ",lbar="LBAR"); B0X=dict(capx="CAPX",ledgo="LEDGO")
