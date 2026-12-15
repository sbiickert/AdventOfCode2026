p ← -@\0 "roygbv"
"obbvb"    # The program
-@\0       # Turn into ASCII
⊂ 0 ≡◇(⊗p) # Get the index of each char in pattern
⧈-         # Get the jump for each char
+⊸(×6≤0)   # Add 6 to all <= zero
/+
