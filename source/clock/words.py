"""What CLOCK can say. To make voice.txt again: python words.py, after setting up ../spell/voice"""
N="one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen".split()
O="first second third fourth fifth sixth seventh eighth ninth tenth eleventh twelfth thirteenth fourteenth fifteenth sixteenth seventeenth eighteenth nineteenth twentieth".split()
D="monday tuesday wednesday thursday friday saturday sunday".split()
M="january february march april may june july august september october november december".split()
S=1.12
ITEMS=[("N%d"%(i+1),w,S) for i,w in enumerate(N)]+[("T%d"%(i+2),w,S) for i,w in enumerate("twenty thirty forty fifty".split())]+[("OH","/ow",1.9),("OCLOCK","o'clock",S),("TIME","the time is",S),("MIDDAY","midday",S),("MIDNIGHT","midnight",S),
 ("MORN","in the morning",S),("AFTER","in the afternoon",S),("EVE","in the evening",S),("ALARM","alarm set for",S),("WAKE","wake up. wake up",1.2),("CHON","chimes on",S),("CHOFF","chimes off",S),("BYE","good bye",S),("ITIS","today is",S),("THE","the",S),("OF","of",S),("PAUSE","~5",1),("HELLO","hello",S)]+[("O%d"%(i+1),w,S) for i,w in enumerate(O)]+[("O30","thirtieth",S)]+[("D%d"%(i+1),w,S) for i,w in enumerate(D)]+[("M%d"%(i+1),w,S) for i,w in enumerate(M)]
if __name__=="__main__":
    import sys,os; h=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,h+'/../spell/voice'); from voice import make; make(ITEMS,h+'/voice.txt')
