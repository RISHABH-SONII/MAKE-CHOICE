 
import os
count = 0 
for i in range(0 , 29) : 
    try : 
        old = "avatars-{}.png".format(i)
        new = "avatars-{}.png".format(count)
        os.rename(old , new)
        
    except : 
        continue
    else : 
        count += 1 