<VERSION ZIP>
<CONSTANT RELEASEID 1>
<SETG USE-SCORING? T>
<INSERT-FILE "parser">

<CONSTANT GAME-BANNER
"THE WINTER WINDOW|
A Snowbound Fable in ZIL|
(An original story inspired by the premise of the short film \"Alma\")">

;"Points: enter the shop 5, open the drum 5, play the music box 10, unlock the workshop 5,
  read the ledger 5, stop the clockwork heart 15, walk out free 5"
<CONSTANT MAX-SCORE 50>

;"Turns you have spent inside the shop; at CLAIM-LIMIT you become one of its dolls"
<GLOBAL CLAIM-TURNS 0>
<CONSTANT CLAIM-LIMIT 45>

<GLOBAL SAW-WINDOW-DOLL <>>
<GLOBAL HEART-STOPPED <>>
<GLOBAL READ-LEDGER <>>

;"==========================================================================="
;" Verbs"
;"==========================================================================="

<SYNTAX WIND OBJECT = V-WIND>
<SYNTAX WIND UP OBJECT = V-WIND>
<SYNTAX WIND OBJECT WITH OBJECT (HAVE HELD CARRIED) = V-WIND>
<VERB-SYNONYM WIND CRANK>

<ROUTINE V-WIND ()
    <TELL "There's nothing to wind on " T ,PRSO "." CR>>

<SYNTAX PLAY OBJECT = V-PLAY>

<ROUTINE V-PLAY ()
    <TELL "You can't play " T ,PRSO "." CR>>

<SYNTAX STOP OBJECT = V-STOP>
<SYNTAX JAM OBJECT WITH OBJECT (HAVE HELD CARRIED) = V-JAM>
<SYNTAX JAM OBJECT (HAVE HELD CARRIED) IN OBJECT = V-JAM-IN>
<VERB-SYNONYM JAM WEDGE>

<ROUTINE V-STOP ()
    <TELL "You can't stop " T ,PRSO " just by wishing it." CR>>

<ROUTINE V-JAM ()
    <TELL "There's nowhere on " T ,PRSO " to wedge " T ,PRSI "." CR>>

;"JAM X IN Y becomes JAM Y WITH X"
<ROUTINE V-JAM-IN ("AUX" O)
    <SET O ,PRSO>
    <SETG PRSO ,PRSI>
    <SETG PRSI .O>
    <PERFORM ,V?JAM ,PRSO ,PRSI>
    <RTRUE>>

<SYNTAX ATTACK OBJECT (FIND ATTACKBIT) (TOUCH) WITH OBJECT (HAVE HELD CARRIED) = V-ATTACK>

<SYNTAX RING OBJECT = V-RING>
<VERB-SYNONYM RING JINGLE>

<ROUTINE V-RING ()
    <TELL "You can't ring " T ,PRSO "." CR>>

;"The library has PUSH but not PRESS"
<SYNTAX PRESS OBJECT (TOUCH) = V-PUSH>

<SYNTAX LISTEN = V-LISTEN>
<SYNTAX LISTEN TO OBJECT = V-LISTEN-TO>

<ROUTINE V-LISTEN ()
    <COND (<AND <IN? ,PLAYER ,LANE> <NOT ,HEART-STOPPED>>
           <TELL "Snow hushes everything. Under the hush, very faintly, something goes tick... tick... from the direction of the toyshop." CR>)
          (<OR ,HEART-STOPPED <NOT <IN-SHOP?>>>
           <TELL "Only the soft hiss of falling snow." CR>)
          (T
           <TELL "Tick. Tick. Tick. Slow and patient, like a great heart beating somewhere behind the walls." CR>)>>

<ROUTINE V-LISTEN-TO ()
    <V-LISTEN>>

<SYNTAX HELP = V-HELP>
<VERB-SYNONYM HELP HINT HINTS ABOUT>

<ROUTINE V-HELP ()
    <TELL "THE WINTER WINDOW is a short game of about fifty moves. Look closely at things, open what can be opened, and don't linger in the shop: it is patient, but not forever. And whatever you do, don't pick up the girl on the counter. Useful verbs include WIND, PLAY, READ, LISTEN, STOP and JAM, as well as the usual ones." CR>>

<ROUTINE IN-SHOP? ()
    <EQUAL? ,HERE ,SHOP ,WORKSHOP ,DISPLAY-NOOK>>

;"==========================================================================="
;" Setup"
;"==========================================================================="

<ROUTINE GO ()
    <CRLF>
    <TELL "The last bus has gone and the snow has not stopped since noon. You pull your green knitted hat down over your ears and take the short way home, down a lane you have never quite noticed before." CR>
    <CRLF>
    <V-VERSION>
    <CRLF>
    <SETG HERE ,LANE>
    <MOVE ,PLAYER ,HERE>
    <V-LOOK>
    <MAIN-LOOP>>

;"The shop's slow claim on anyone who lingers inside it"
<ROUTINE I-CLAIM ()
    <COND (,HEART-STOPPED <RFALSE>)>
    <SETG CLAIM-TURNS <+ ,CLAIM-TURNS 1>>
    <COND (<==? ,CLAIM-TURNS 12>
           <CRLF> <TELL "Your fingertips have gone cold, colder than the snow ever made them." CR>)
          (<==? ,CLAIM-TURNS 24>
           <CRLF> <TELL "You catch your reflection in a glass case. Your cheeks have a faint, glossy shine, like fresh varnish." CR>)
          (<==? ,CLAIM-TURNS 34>
           <CRLF> <TELL "Your knees creak when you move. Not the way knees should creak. The way hinges do." CR>)
          (<==? ,CLAIM-TURNS 40>
           <CRLF> <TELL "It is getting very hard to blink." CR>)
          (<G=? ,CLAIM-TURNS ,CLAIM-LIMIT>
           <CRLF>
           <JIGS-UP "Your arms fall to your sides and will not lift again. The world goes still and bright and very far away, as if seen through glass. In the morning a new doll stands in the window: a child in a green knitted hat, with your face, smiling a smile you never chose.">)>
    <RFALSE>>

;"==========================================================================="
;" Room 1: The Lane"
;"==========================================================================="

<ROOM LANE
    (IN ROOMS)
    (DESC "Snowbound Lane")
    (FLAGS LIGHTBIT)
    (GLOBAL SNOW)
    (EAST TO SHOP-FRONT)
    (WEST "Your own footprints lead back that way, already filling with snow. Home is the other way, past the shop.")
    (NORTH "A high brick wall, capped with snow.")
    (SOUTH "A high brick wall, capped with snow.")
    (ACTION LANE-F)>

<ROUTINE LANE-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A narrow cobbled lane between high brick walls, ankle-deep in fresh snow. A single gas lamp burns at the corner, and its light makes the falling flakes look like slow sparks. ">
           <COND (,HEART-STOPPED
                  <TELL "To the east, the toyshop's windows are warm and ordinary now, and the lane runs on past it toward home." CR>)
                 (T
                  <TELL "To the east, one shop is still lit: a toyshop, its window glowing amber in the blue dusk." CR>)>)>>

<OBJECT LAMP-POST
    (IN LANE)
    (DESC "gas lamp")
    (SYNONYM LAMP LAMPPOST POST LIGHT)
    (ADJECTIVE GAS IRON)
    (FLAGS NDESCBIT)
    (ACTION LAMP-POST-F)>

<ROUTINE LAMP-POST-F ()
    <COND (<VERB? EXAMINE>
           <TELL "An old iron lamp post. Someone has scratched a column of tally marks into the paint at child height, dozens of them. The newest ones are hardly weathered at all." CR>)
          (<VERB? TAKE CLIMB>
           <TELL "It's slick with ice and far too tall." CR>)>>

<OBJECT SNOW
    (IN LOCAL-GLOBALS)
    (DESC "snow")
    (SYNONYM SNOW FLAKES DRIFT DRIFTS)
    (ADJECTIVE FRESH FALLING)
    (ACTION SNOW-F)>

<ROUTINE SNOW-F ()
    <COND (<VERB? EXAMINE>
           <TELL "Big, soft flakes, falling straight down with no wind to push them. It makes the whole lane feel like the inside of a snow globe." CR>)
          (<VERB? TAKE>
           <TELL "You catch a little on your mitten. It melts before you can do anything with it." CR>)
          (<VERB? SEARCH>
           <TELL "Nothing in it but more of it." CR>)>>

;"==========================================================================="
;" Room 2: Outside the Toyshop"
;"==========================================================================="

<ROOM SHOP-FRONT
    (IN ROOMS)
    (DESC "Outside the Toyshop")
    (FLAGS LIGHTBIT)
    (GLOBAL SNOW SHOP-DOOR BELL)
    (WEST TO LANE)
    (EAST "The lane ends here in a wall of drifted snow. Only the shop is open.")
    (IN TO SHOP IF SHOP-DOOR IS OPEN)
    (NORTH TO SHOP IF SHOP-DOOR IS OPEN)
    (ACTION SHOP-FRONT-F)>

<ROUTINE SHOP-FRONT-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A narrow shopfront of dark green wood. Gilt letters over the door, worn almost to nothing, read only \"...ERTWEE TOYS & AUTOMATA\". A broad display window glows to one side, and the door, set with a little brass bell, is to the north. Snow has drifted against the step, and the lane leads back west.">
           <COND (,HEART-STOPPED
                  <TELL " The street beyond is clear now, all the way home." CR>)
                 (T <CRLF>)>)
          (<AND <==? .RARG ,M-BEG> ,HEART-STOPPED <VERB? WALK> <==? ,PRSO ,P?EAST>>
           <END-GAME>
           <RTRUE>)>>

<OBJECT SHOP-WINDOW
    (IN SHOP-FRONT)
    (DESC "display window")
    (SYNONYM WINDOW GLASS DISPLAY)
    (ADJECTIVE DISPLAY SHOP BROAD)
    (FLAGS NDESCBIT)
    (ACTION SHOP-WINDOW-F)>

<ROUTINE SHOP-WINDOW-F ()
    <COND (<VERB? EXAMINE SEARCH>
           <COND (,HEART-STOPPED
                  <TELL "Just a toyshop window: tin soldiers, a wooden ark, a kite. The children you freed have their faces back." CR>)
                 (<IN? ,TWIN-DOLL ,DISPLAY-NOOK>
                  <SETG SAW-WINDOW-DOLL T>
                  <TELL "Rows of beautiful dolls stand on tiered velvet steps: a boy in a sailor suit, a girl with a hoop, twins in matching coats. Every one of them is startlingly lifelike, down to the eyelashes, and every one of them looks just slightly afraid." CR CR>
                  <TELL "And in the very middle stands a doll in a green knitted hat. It has your freckles. It has the little scar on your chin from the bicycle. It is you, exactly, down to the mitten with the hole in the thumb." CR CR>
                  <TELL "Behind you, the brass bell over the door gives a single, tiny ting." CR>)
                 (T
                  <TELL "The velvet steps in the window have a gap in the middle, where the doll with your face used to stand." CR>)>)
          (<VERB? ATTACK OPEN>
           <TELL "The glass is thick and old and doesn't so much as rattle." CR>)>>

<OBJECT SHOP-DOOR
    (IN LOCAL-GLOBALS)
    (DESC "shop door")
    (SYNONYM DOOR)
    (ADJECTIVE SHOP GREEN STREET FRONT)
    (GENERIC SHOP-DOOR-GENERIC)
    (FLAGS DOORBIT OPENABLEBIT NDESCBIT)
    (ACTION SHOP-DOOR-F)>

;"The little brass bell on a spring over the street door, reachable from either side.
  Ringing it only makes a noise: the shop opens when it chooses to, not when asked."
<OBJECT BELL
    (IN LOCAL-GLOBALS)
    (DESC "brass bell")
    (SYNONYM BELL SPRING)
    (ADJECTIVE BRASS LITTLE SMALL DOOR)
    (FLAGS NDESCBIT)
    (ACTION BELL-F)>

<ROUTINE BELL-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A little brass bell hung on a coiled spring above the street door, polished bright by years of small hands reaching up to it." CR>)
          (<VERB? RING PUSH RUB PULL ATTACK>
           <COND (,HEART-STOPPED
                  <TELL "Ting-a-ling! It sounds like an ordinary shop bell now, cheerful and a little tinny." CR>)
                 (<IN? ,PLAYER ,SHOP-FRONT>
                  <TELL "Ting! The bell's voice is bright and sweet and carries much farther than a little bell should. ">
                  <COND (<FSET? ,SHOP-DOOR ,OPENBIT>
                         <TELL "The open doorway waits." CR>)
                        (T
                         <TELL "You wait, stamping your feet in the snow, but nobody comes to the door." CR>)>)
                 (T
                  <TELL "Ting! The sound hangs in the warm air far longer than it should. On every shelf, the dolls are very, very still." CR>)>)
          (<VERB? TAKE>
           <TELL "It's fixed firmly to its spring." CR>)>>

<ROUTINE SHOP-DOOR-GENERIC (TBL)
    <COND (<NOT <IN? ,PLAYER ,SHOP>> <RFALSE>)
          (,HEART-STOPPED ,SHOP-DOOR)
          (T ,WORKSHOP-DOOR)>>

<ROUTINE SHOP-DOOR-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A green wooden door with a frosted pane and a small brass bell on a spring above it. It is ">
           <COND (<FSET? ,SHOP-DOOR ,OPENBIT> <TELL "open">)
                 (T <TELL "closed">)>
           <TELL "." CR>)
          (<VERB? OPEN>
           <COND (<FSET? ,SHOP-DOOR ,OPENBIT>
                  <TELL "It's already open." CR>)
                 (<IN? ,PLAYER ,SHOP-FRONT>
                  <COND (<OR ,SAW-WINDOW-DOLL ,HEART-STOPPED>
                         <FSET ,SHOP-DOOR ,OPENBIT>
                         <TELL "Before your mitten even touches the handle, the door swings inward on its own. The bell rings, sweet and bright, as though you were expected." CR>)
                        (T
                         <TELL "The handle won't turn. A card in the frosted pane reads CLOSED, though the lights are on." CR>)>)
                 (,HEART-STOPPED
                  <FSET ,SHOP-DOOR ,OPENBIT>
                  <TELL "The door opens easily now. Cold, clean air blows in." CR>)
                 (T
                  <TELL "The handle won't move. It feels as if someone very strong is holding it from the other side." CR>)>)
          (<VERB? ATTACK>
           <TELL "You pound on the door. The bell jingles mockingly." CR>)>>

;"==========================================================================="
;" Room 3: The Toyshop"
;"==========================================================================="

<ROOM SHOP
    (IN ROOMS)
    (DESC "Toyshop")
    (FLAGS LIGHTBIT)
    (GLOBAL SHOP-DOOR BELL)
    (SOUTH TO SHOP-FRONT IF SHOP-DOOR IS OPEN)
    (OUT TO SHOP-FRONT IF SHOP-DOOR IS OPEN)
    (WEST TO DISPLAY-NOOK)
    (NORTH TO WORKSHOP IF WORKSHOP-DOOR IS OPEN ELSE "The workshop door is closed.")
    (ACTION SHOP-F)>

<GLOBAL SHOP-ENTERED <>>

<ROUTINE SHOP-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "It is warmer in here than any shop should be. Shelves climb every wall to the ceiling, crowded with dolls: porcelain, wax, carved wood, cloth. ">
           <COND (,HEART-STOPPED
                  <TELL "They are only dolls now, their glass eyes empty and fixed.">)
                 (T
                  <TELL "Their glass eyes all seem to be pointed at you, though you never see one move.">)>
           <TELL " A long oak counter runs across the back of the room, and behind it a narrow door leads north. The window display is through an arch to the west; the street door is south." CR>)
          (<AND <==? .RARG ,M-ENTER> <NOT ,SHOP-ENTERED>>
           <SETG SHOP-ENTERED T>
           <FCLEAR ,SHOP-DOOR ,OPENBIT>
           <MOVE ,TWIN-DOLL ,COUNTER>
           <SETG SCORE <+ ,SCORE 5>>
           <QUEUE I-CLAIM -1>
           <TELL "The door closes behind you, gently, and the bell gives one last soft ting. You hear the lock turn by itself." CR CR>
           <RFALSE>)>>

<OBJECT DOLLS
    (IN SHOP)
    (DESC "dolls")
    (SYNONYM DOLLS SHELVES SHELF FACES)
    (ADJECTIVE PORCELAIN WAX CLOTH GLASS)
    (FLAGS NDESCBIT PLURALBIT)
    (ACTION DOLLS-F)>

<ROUTINE DOLLS-F ()
    <COND (<VERB? EXAMINE>
           <COND (,HEART-STOPPED
                  <TELL "Ordinary dolls with blank, painted faces. Whoever they used to be has gone home." CR>)
                 (T
                  <TELL "Hundreds of them. The oldest wear lace collars and button boots; the newest wear sneakers and puffy jackets. The faces are astonishingly realistic: freckles, chapped lips, a chipped front tooth. When you look away and back, you could swear their heads have turned a fraction toward you." CR>)>)
          (<VERB? TAKE>
           <TELL "Your hand stops an inch from the shelf. You can't make yourself touch them." CR>)
          (<VERB? WAKE>
           <TELL "You whisper to them. Nothing. But somewhere behind the walls, the ticking seems to quicken, just for a moment." CR>)>>

<OBJECT COUNTER
    (IN SHOP)
    (DESC "oak counter")
    (SYNONYM COUNTER)
    (ADJECTIVE OAK LONG)
    (FLAGS NDESCBIT SURFACEBIT CONTBIT OPENBIT)
    (CAPACITY 50)
    (ACTION COUNTER-F)>

<ROUTINE COUNTER-F ()
    <COND (<VERB? EXAMINE>
           <TELL "Polished oak, worn pale where countless small hands have rested on it. A shallow drawer is set into its front">
           <COND (<FSET? ,DRAWER ,OPENBIT> <TELL ", standing open">)>
           <TELL ". On top: ">
           <COND (<FIRST? ,COUNTER>
                  <PRINT-CONTENTS ,COUNTER>)
                 (T <TELL "nothing">)>
           <TELL "." CR>)>>

<ROUTINE PRINT-CONTENTS (C "AUX" O N)
    <SET O <FIRST? .C>>
    <REPEAT ()
        <COND (<NOT .O> <RETURN>)>
        <SET N <NEXT? .O>>
        <TELL A .O>
        <COND (<AND .N <NOT <NEXT? .N>>> <TELL " and ">)
              (.N <TELL ", ">)>
        <SET O .N>>>

<OBJECT DRAWER
    (IN SHOP)
    (DESC "counter drawer")
    (SYNONYM DRAWER)
    (ADJECTIVE SHALLOW COUNTER)
    (FLAGS NDESCBIT CONTBIT OPENABLEBIT LOCKEDBIT)
    (CAPACITY 10)
    (ACTION DRAWER-F)>

<ROUTINE DRAWER-F ()
    <COND (<VERB? OPEN>
           <COND (<FSET? ,DRAWER ,OPENBIT> <TELL "It's already open." CR>)
                 (<FSET? ,DRAWER ,LOCKEDBIT>
                  <TELL "The drawer won't budge. There's no keyhole, only a small brass rosette in the shape of a musical note." CR>)
                 (T <RFALSE>)>)
          (<VERB? UNLOCK>
           <TELL "There's no keyhole, only a small brass rosette in the shape of a musical note." CR>)>>

<OBJECT IRON-KEY
    (IN DRAWER)
    (DESC "black iron key")
    (SYNONYM KEY)
    (ADJECTIVE BLACK IRON HEAVY)
    (FLAGS TAKEBIT TOOLBIT)
    (ACTION IRON-KEY-F)>

<ROUTINE IRON-KEY-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A heavy key of black iron. Its bow is shaped like a tiny pair of hands, folded." CR>)>>

;"The doll with your face"
<OBJECT TWIN-DOLL
    (IN DISPLAY-NOOK)
    (DESC "doll with your face")
    (SYNONYM DOLL TWIN GIRL FACE)
    (ADJECTIVE MY YOUR GREEN)
    (FLAGS NARTICLEBIT)
    (ACTION TWIN-DOLL-F)>

<ROUTINE TWIN-DOLL-F ()
    <COND (<VERB? EXAMINE>
           <COND (,HEART-STOPPED
                  <TELL "The doll's face has smoothed into something plain and painted, a doll's face, nobody's at all. It's quite a nice doll, really." CR>)
                 (T
                  <TELL "It is you. The green hat, the freckles, the scar on the chin, the mitten with the hole in the thumb. Its glass eyes are exactly your color. It is holding out one small hand, palm up, the way you would to help someone over a puddle. It wants you to take it." CR>)>)
          (<VERB? TAKE RUB PUSH PULL WAKE>
           <COND (,HEART-STOPPED
                  <COND (<VERB? TAKE>
                         <MOVE ,TWIN-DOLL ,PLAYER>
                         <TELL "You tuck the plain little doll under your arm. It doesn't seem fair to leave it here alone." CR>)
                        (T <TELL "It's just a doll now." CR>)>)
                 (T
                  <JIGS-UP "Your mitten closes around its small hand, and its hand closes back. The shop tilts. For a moment you are looking at a girl in a green hat from very close up, and then you are looking out through two cool glass eyes at a girl in a green hat who is wiping her hands on her coat and walking calmly out into the snow. She does not look back. The bell rings. You cannot even blink.">)>)
          (<VERB? ATTACK>
           <TELL "You raise your hand, and the doll raises its hand at the same moment, exactly like a mirror. You lower yours, quickly." CR>)>>

<OBJECT TOY-DRUM
    (IN SHOP)
    (DESC "toy drum")
    (FDESC "On the floor by the counter sits a toy drum, painted red and gold.")
    (SYNONYM DRUM)
    (ADJECTIVE TOY RED GOLD TIN)
    (FLAGS TAKEBIT CONTBIT OPENABLEBIT)
    (CAPACITY 5)
    (ACTION TOY-DRUM-F)>

<ROUTINE TOY-DRUM-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A child's tin drum, red and gold, with a skin of yellowed parchment. Something rattles inside when you move it. The skin is held by a hoop that ">
           <COND (<FSET? ,TOY-DRUM ,OPENBIT> <TELL "has been pried off." CR>)
                 (T <TELL "looks as though it could be pried off." CR>)>)
          (<VERB? OPEN>
           <COND (<FSET? ,TOY-DRUM ,OPENBIT> <TELL "It's already open." CR>)
                 (T
                  <FSET ,TOY-DRUM ,OPENBIT>
                  <COND (<NOT <FSET? ,TOY-DRUM ,TOUCHBIT>>
                         <SETG SCORE <+ ,SCORE 5>>)>
                  <FSET ,TOY-DRUM ,TOUCHBIT>
                  <TELL "You pry off the hoop and lift the drum skin">
                  <COND (<IN? ,BRASS-KEY ,TOY-DRUM>
                         <TELL ". Inside, among a few dead moths, lies a little brass winding key." CR>)
                        (T <TELL "." CR>)>)>)
          (<VERB? PLAY ATTACK>
           <TELL "You tap the drum. Bom. Every doll on every shelf is suddenly, perfectly still, in a way that makes you realize they weren't quite still before." CR>)>>

<OBJECT BRASS-KEY
    (IN TOY-DRUM)
    (DESC "brass winding key")
    (SYNONYM KEY WINDER CRANK)
    (ADJECTIVE BRASS WINDING LITTLE SMALL)
    (FLAGS TAKEBIT TOOLBIT)
    (ACTION BRASS-KEY-F)>

<ROUTINE BRASS-KEY-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A little brass key with a butterfly-shaped grip, the kind used to wind clockwork toys." CR>)>>

<OBJECT MUSIC-BOX
    (IN COUNTER)
    (DESC "music box")
    (SYNONYM BOX MUSICBOX)
    (ADJECTIVE MUSIC ROSEWOOD)
    (FLAGS CONTBIT TRANSBIT)
    (CAPACITY 1)
    (ACTION MUSIC-BOX-F)>

<GLOBAL MUSIC-PLAYED <>>

<ROUTINE MUSIC-BOX-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A rosewood music box with a glass lid. Inside, a tiny porcelain dancer stands on a brass comb. There's a small square winding hole in its side">
           <COND (<IN? ,BRASS-KEY ,MUSIC-BOX> <TELL ", with a brass winding key fitted into it">)>
           <TELL ". It is connected to the counter by a thin brass rod that disappears into the wood." CR>)
          (<VERB? OPEN>
           <TELL "The glass lid is sealed. The box is meant to be wound, not opened." CR>)
          (<AND <VERB? PUT-IN> <==? ,PRSI ,MUSIC-BOX>>
           <COND (<==? ,PRSO ,BRASS-KEY>
                  <MOVE ,BRASS-KEY ,MUSIC-BOX>
                  <TELL "The brass key slides into the winding hole and fits perfectly." CR>)
                 (T <TELL "That doesn't fit the winding hole." CR>)>)
          (<VERB? WIND PLAY>
           <COND (<AND <NOT <IN? ,BRASS-KEY ,MUSIC-BOX>>
                       <OR <NOT ,PRSI> <N==? ,PRSI ,BRASS-KEY>>
                       <NOT <IN? ,BRASS-KEY ,PLAYER>>>
                  <TELL "There's a square winding hole, but nothing to wind it with." CR>)
                 (T
                  <MOVE ,BRASS-KEY ,MUSIC-BOX>
                  <PLAY-MUSIC-BOX>)>)>>

<ROUTINE PLAY-MUSIC-BOX ()
    <TELL "You turn the little key until it won't turn any further, and let go." CR CR>
    <TELL "A lullaby spills out, thin and silvery, the kind of tune you feel you've always known. The porcelain dancer turns. And all around the shop, with a sound like a hundred tiny doors creaking, every doll on every shelf turns its head to watch her instead of you." CR CR>
    <COND (,MUSIC-PLAYED
           <TELL "The drawer is already open. The dolls' heads slowly turn back toward you as the tune winds down." CR>)
          (T
           <SETG MUSIC-PLAYED T>
           <SETG SCORE <+ ,SCORE 10>>
           <FCLEAR ,DRAWER ,LOCKEDBIT>
           <FSET ,DRAWER ,OPENBIT>
           <SETG CLAIM-TURNS <- ,CLAIM-TURNS 8>>
           <TELL "Click. The shallow drawer in the counter slides open on its own. For a few breaths, with every glass eye turned away, you feel warm all the way to your fingertips again." CR>)>>

<OBJECT WORKSHOP-DOOR
    (IN SHOP)
    (DESC "workshop door")
    (SYNONYM DOOR KEYHOLE)
    (ADJECTIVE NARROW WORKSHOP NORTH BACK)
    (FLAGS DOORBIT OPENABLEBIT LOCKEDBIT NDESCBIT)
    (ACTION WORKSHOP-DOOR-F)>

<ROUTINE WORKSHOP-DOOR-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A narrow door behind the counter, painted to look like part of the wall. It has a large black keyhole. A sign on it reads PRIVATE. The ticking is louder near it. It is ">
           <COND (<FSET? ,WORKSHOP-DOOR ,OPENBIT> <TELL "open." CR>)
                 (<FSET? ,WORKSHOP-DOOR ,LOCKEDBIT> <TELL "locked." CR>)
                 (T <TELL "closed." CR>)>)
          (<AND <VERB? OPEN> <FSET? ,WORKSHOP-DOOR ,LOCKEDBIT>>
           <TELL "It's locked. The keyhole is big and black." CR>)
          (<VERB? UNLOCK>
           <COND (<NOT <FSET? ,WORKSHOP-DOOR ,LOCKEDBIT>>
                  <TELL "It's already unlocked." CR>)
                 (<==? ,PRSI ,IRON-KEY>
                  <FCLEAR ,WORKSHOP-DOOR ,LOCKEDBIT>
                  <FSET ,WORKSHOP-DOOR ,OPENBIT>
                  <SETG SCORE <+ ,SCORE 5>>
                  <TELL "The iron key turns with a grinding clunk, and the narrow door swings open. The ticking pours out, loud and slow." CR>)
                 (T
                  <TELL "That doesn't fit the big black keyhole." CR>)>)>>

;"==========================================================================="
;" Room 4: The Window Display"
;"==========================================================================="

<ROOM DISPLAY-NOOK
    (IN ROOMS)
    (DESC "Window Display")
    (FLAGS LIGHTBIT)
    (EAST TO SHOP)
    (OUT TO SHOP)
    (ACTION DISPLAY-NOOK-F)>

<ROUTINE DISPLAY-NOOK-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A shallow nook behind the display window, lined with tiered velvet steps. Through the glass, the snowy street is blurred and blue and very far away, like something remembered. The dolls on the steps all face the street, waiting to be seen. The shop is back east." CR>)>>

<OBJECT WINDOW-DOLLS
    (IN DISPLAY-NOOK)
    (DESC "window dolls")
    (SYNONYM DOLLS BOY SAILOR STEPS)
    (ADJECTIVE WINDOW VELVET)
    (FLAGS NDESCBIT PLURALBIT)
    (ACTION WINDOW-DOLLS-F)>

<ROUTINE WINDOW-DOLLS-F ()
    <COND (<VERB? EXAMINE>
           <TELL "From behind, you can see that each doll has a tiny brass keyhole between its shoulder blades, and that each keyhole is connected by a hair-fine wire to the floor. The wires all run the same way: north, toward the back of the shop." CR>)
          (<VERB? TAKE>
           <TELL "They are wired to the floor." CR>)>>

<OBJECT WIRES
    (IN DISPLAY-NOOK)
    (DESC "fine wires")
    (SYNONYM WIRE WIRES)
    (ADJECTIVE FINE BRASS HAIR-FINE)
    (FLAGS NDESCBIT PLURALBIT)
    (ACTION WIRES-F)>

<ROUTINE WIRES-F ()
    <COND (<VERB? EXAMINE>
           <TELL "Hair-fine brass wires running from every doll's back, under the floorboards, toward the back of the shop. They tremble, very slightly, in time with the ticking." CR>)
          (<VERB? PULL TAKE ATTACK>
           <TELL "You tug at one. It is as strong as piano wire and doesn't give at all. Somewhere a doll's head twitches." CR>)>>

;"==========================================================================="
;" Room 5: The Workshop"
;"==========================================================================="

<ROOM WORKSHOP
    (IN ROOMS)
    (DESC "Workshop")
    (FLAGS LIGHTBIT)
    (SOUTH TO SHOP)
    (OUT TO SHOP)
    (ACTION WORKSHOP-F)>

<ROUTINE WORKSHOP-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A cramped back room that smells of glue, varnish and hot brass. A workbench runs along one wall under a hanging lamp. ">
           <COND (,HEART-STOPPED
                  <TELL "The great clockwork heart that fills the far wall is still and silent, its gears locked.">)
                 (T
                  <TELL "The entire far wall is a single enormous clockwork mechanism, wheels within wheels, with a great brass heart at its center that swells and settles, swells and settles, with every tick. Hundreds of hair-fine wires run into it from under the floor.">)>
           <TELL " The shop is back south." CR>)>>

<OBJECT WORKBENCH
    (IN WORKSHOP)
    (DESC "workbench")
    (SYNONYM BENCH WORKBENCH TABLE)
    (ADJECTIVE WORK SCARRED)
    (FLAGS NDESCBIT SURFACEBIT CONTBIT OPENBIT)
    (CAPACITY 50)
    (ACTION WORKBENCH-F)>

<ROUTINE WORKBENCH-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A scarred workbench strewn with tiny tools, pots of flesh-colored paint, and glass eyes sorted by color into a tray. On it: ">
           <COND (<FIRST? ,WORKBENCH> <PRINT-CONTENTS ,WORKBENCH>)
                 (T <TELL "nothing else of interest">)>
           <TELL "." CR>)>>

<OBJECT GLASS-EYES
    (IN WORKSHOP)
    (DESC "tray of glass eyes")
    (SYNONYM EYES TRAY)
    (ADJECTIVE GLASS)
    (FLAGS NDESCBIT)
    (ACTION GLASS-EYES-F)>

<ROUTINE GLASS-EYES-F ()
    <COND (<VERB? EXAMINE>
           <TELL "Brown, blue, grey, green, hazel. One compartment, labeled in neat handwriting with your name, holds a pair exactly the color of your own." CR>)
          (<VERB? TAKE>
           <TELL "You'd rather not touch them." CR>)>>

<OBJECT LEDGER
    (IN WORKBENCH)
    (DESC "leather ledger")
    (SYNONYM LEDGER BOOK NAMES)
    (ADJECTIVE LEATHER OLD)
    (FLAGS TAKEBIT READBIT)
    (ACTION LEDGER-F)>

<ROUTINE LEDGER-F ()
    <COND (<VERB? EXAMINE READ>
           <TELL "Page after page of names in brown ink, each with a date and a single word: WINDOW, SHELF, SHELF, WINDOW. The oldest entries are over a century old. The newest line is written in fresh ink, still a little wet. It is your name, and beside it, the word WINDOW." CR CR>
           <TELL "On the inside back cover, in a different, shakier hand, someone has written: \"It all runs on the heart. Stop the heart and the wires go slack. It won't stop for hands. It needs something hard in its teeth.\"" CR>
           <COND (<NOT ,READ-LEDGER>
                  <SETG READ-LEDGER T>
                  <SETG SCORE <+ ,SCORE 5>>)>
           <RTRUE>)>>

<OBJECT MALLET
    (IN WORKBENCH)
    (DESC "wooden mallet")
    (SYNONYM MALLET HAMMER)
    (ADJECTIVE WOODEN SMALL)
    (FLAGS TAKEBIT)
    (ACTION MALLET-F)>

<ROUTINE MALLET-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A small wooden mallet, the kind used to tap pegs into doll joints." CR>)>>

<OBJECT CLOCK-HEART
    (IN WORKSHOP)
    (DESC "clockwork heart")
    (SYNONYM HEART CLOCK GEARS TEETH)
    (ADJECTIVE GREAT BRASS CLOCKWORK)
    (FLAGS NDESCBIT ATTACKBIT)
    (ACTION CLOCK-HEART-F)>

<ROUTINE CLOCK-HEART-F ()
    <COND (,HEART-STOPPED
           <COND (<VERB? EXAMINE>
                  <TELL "Silent and still. The iron key is wedged fast between its two largest gears." CR>)
                 (T <TELL "It's stopped, and it's staying stopped." CR>)>)
          (<VERB? EXAMINE>
           <TELL "A great brass heart the size of a wardrobe, swelling and settling as the gears drive it. At the bottom, two enormous gears mesh together, their teeth grinding past each other with every tick. Every wire from the shop ends here." CR>)
          (<VERB? STOP TAKE PUSH PULL>
           <TELL "You grab at the gears and push with all your strength. They don't even slow down, and you snatch your hand back before it's caught in the teeth." CR>)
          (<VERB? ATTACK>
           <COND (<AND ,PRSI <==? ,PRSI ,MALLET>>
                  <TELL "You whack the heart with the mallet. It rings like a bell, and the whole shop shudders, but the gears keep turning. Hitting it won't do; it needs something jammed in its teeth." CR>)
                 (T
                  <TELL "You hurt your hand and the heart doesn't notice." CR>)>)
          (<OR <VERB? JAM>
               <AND <VERB? PUT-IN PUT-ON> <==? ,PRSI ,CLOCK-HEART>>>
           <COND (<VERB? JAM> <JAM-HEART ,PRSI>)
                 (T <JAM-HEART ,PRSO>)>)>>

<ROUTINE JAM-HEART (OBJ)
    <COND (<==? .OBJ ,IRON-KEY>
           <STOP-HEART>)
          (<==? .OBJ ,MALLET>
           <TELL "You shove the mallet into the gears. They chew it to splinters in three ticks and spit them out." CR>
           <REMOVE ,MALLET>)
          (<==? .OBJ ,BRASS-KEY>
           <TELL "The little brass key is too small; the gears flick it aside and it skitters back under the bench." CR>
           <MOVE ,BRASS-KEY ,WORKSHOP>)
          (T
           <TELL "That's not hard enough to stop those gears." CR>)>>

<ROUTINE STOP-HEART ()
    <REMOVE ,IRON-KEY>
    <SETG HEART-STOPPED T>
    <DEQUEUE I-CLAIM>
    <FSET ,SHOP-DOOR ,OPENBIT>
    <SETG SCORE <+ ,SCORE 15>>
    <TELL "You jam the heavy iron key between the two great gears. They bite down on it. The whole wall groans, the heart swells... and swells... and does not settle. With a shriek of brass, the iron key holds, and the mechanism stops." CR CR>
    <TELL "In the silence you hear the wires go slack under the floor, all at once, like a hundred harp strings cut. And then, from the shop, from the window, from every shelf, you hear something you did not expect: children. Yawning. Laughing. Someone calling for their mother. Footsteps running past the workshop door, the bell over the street door jangling again and again and again." CR CR>
    <TELL "Then the shop is quiet, and the cold in your fingers is gone. Out front, the street door stands wide open, letting in the snow." CR>>

;"==========================================================================="
;" Ending"
;"==========================================================================="

<ROUTINE END-GAME ()
    <SETG SCORE <+ ,SCORE 5>>
    <TELL "You walk east, past where the drifts used to be. The lane opens onto your own street, and there is your own front window, yellow and warm, and someone in it watching for you." CR CR>
    <COND (<IN? ,TWIN-DOLL ,PLAYER>
           <TELL "You set the plain little doll on the windowsill when you get in. It looks out at the snow all night, but it's only a doll, and it doesn't mind." CR CR>)>
    <TELL "Behind you, the snow fills in your footprints, and by morning nobody can find the lane at all.">
    <CRLF> <CRLF>
    <TELL "    *** You have gone home ***" CR CR>
    <V-SCORE>
    <QUIT>>
