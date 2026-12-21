import argparse
import ctypes
from ctypes import wintypes

parser = argparse.ArgumentParser()
parser.add_argument("--hwnd", required=True, type=int)
parser.add_argument("--width", required=True, type=int)
parser.add_argument("--height", required=True, type=int)
args = parser.parse_args()
user = ctypes.windll.user32
hwnd = wintypes.HWND(args.hwnd)
assert user.IsWindow(hwnd), "Invalid Roblox HWND"
rect = wintypes.RECT(0, 0, args.width, args.height)
style = user.GetWindowLongW(hwnd, -16)
extended = user.GetWindowLongW(hwnd, -20)
assert user.AdjustWindowRectEx(ctypes.byref(rect), style, False, extended)
assert user.SetWindowPos(hwnd, None, 40, 40, rect.right - rect.left, rect.bottom - rect.top, 0x0414)
actual = wintypes.RECT()
assert user.GetClientRect(hwnd, ctypes.byref(actual))
print(str(actual.right) + "x" + str(actual.bottom))
