"""builds CLOCK. Run from this folder"""
import sys; sys.path.insert(0,'../speech'); from speech import build
build(open('clock.src').read(),'voice.txt','CLOCK')
