<VERSION XZIP>
<CONSTANT RELEASEID 1>
<SETG USE-SCORING? T>
<DELAY-DEFINITION PLAYER>
<INSERT-FILE "parser">

<REPLACE-DEFINITION PLAYER
    <OBJECT PLAYER
        (DESC "you")
        (FLAGS NARTICLEBIT PLURALBIT PERSONBIT TOUCHBIT)
        (CAPACITY -1)
        (ACTION PLAYER-F)>
    <ROUTINE PLAYER-F ()
        <COND (<NOT <=? ,PRSO ,PLAYER>> <RFALSE>)
              (<VERB? EXAMINE> <DESCRIBE-ME> <RTRUE>)>>
    <GLOBAL CURRENT-PLAYER PLAYER>>

<CONSTANT GAME-BANNER
"HAND-ME-DOWNS|
A nerd, a gacha machine, and a big sister who always wanted a little one.|
A ZIL adaptation of the tile RPG. Type HELP for help.">

;"Points: first proper outfit 5, the ladies' 5, the truth to a friend 5,
  capsule to Kuroda 5, the analysis 5, the legend 5, the research grant 5,
  first shift 5, the blue capsule 10, a yes under the lanterns 10"
<CONSTANT MAX-SCORE 65>

;"==========================================================================="
;" State"
;"==========================================================================="

;"Day 1 is Monday the 20th of April; day 7 is Sunday the 26th, Sakura Night"
<GLOBAL DAY 1>

<CONSTANT PH-MORNING 1>
<CONSTANT PH-DAY 2>
<CONSTANT PH-EVENING 3>
<CONSTANT PH-NIGHT 4>
<GLOBAL PHASE 1>
<GLOBAL PHASE-TURNS 0>

;"Money is kept in hundreds of yen: 100 is ten thousand yen"
<GLOBAL YEN 30>

;"The cure: 0 nothing, 1 Kuroda has the capsule, 2 the analysis (folklore),
  3 the legend, 4 the blue capsule"
<GLOBAL CURE 0>
<GLOBAL ANALYSIS-DAY 0>
<GLOBAL GOT-GRANT <>>
<GLOBAL KURODA-TOLD <>>
<GLOBAL KURODA-BLUE <>>

<GLOBAL HIRED <>>
<GLOBAL SHIFTS 0>
<GLOBAL WORKED-DAY 0>

<GLOBAL KENJI-LOVE 0>
<GLOBAL YUI-LOVE 0>
<GLOBAL KENJI-DAY 0>
<GLOBAL YUI-DAY 0>
<GLOBAL MIKA-DAY 0>
<GLOBAL KENJI-MET <>>
<GLOBAL YUI-MET <>>
<GLOBAL KENJI-TOLD <>>
<GLOBAL YUI-TOLD <>>
<GLOBAL KENJI-GOWN <>>
<GLOBAL KENJI-FRAG <>>
<GLOBAL KENJI-LENT <>>
<GLOBAL YUI-LENT <>>
<GLOBAL YUI-PUDDING <>>
<GLOBAL KENJI-CHAT 0>
<GLOBAL YUI-CHAT 0>

<GLOBAL DATE <>>
<GLOBAL LANTERNS-LIT <>>
<GLOBAL CONFESSED <>>
;"0 nobody asked, 1 no, 2 friends, 3 yes"
<GLOBAL ANSWER 0>
<GLOBAL ANSWERER <>>

<GLOBAL SOAKED <>>
<GLOBAL DRESSED-ONCE <>>
<GLOBAL TRUTH-ONCE <>>
<GLOBAL LADIES-ONCE <>>
<GLOBAL GENTS-ONCE <>>
<GLOBAL MIDNIGHT <>>
<GLOBAL MIKA-COVER <>>
<GLOBAL BRA-ONCE <>>
<GLOBAL MAID-HIRED <>>
<GLOBAL AUDITION <>>
<GLOBAL MAID-SHIFTS 0>
<GLOBAL YUI-MAID-SEEN <>>
<GLOBAL YUI-OMURICE <>>
<GLOBAL CRANE-TRIES 0>
<GLOBAL KENJI-PLUSH <>>
<GLOBAL KENJI-PLAYED 0>
<GLOBAL HAIR 1>

<CONSTANT DAY-NAMES
    <LTABLE (PURE) "MONDAY THE 20TH OF APRIL" "TUESDAY THE 21ST" "WEDNESDAY THE 22ND"
            "THURSDAY THE 23RD" "FRIDAY THE 24TH" "SATURDAY THE 25TH"
            "SUNDAY THE 26TH: SAKURA NIGHT">>

<CONSTANT WEEKDAYS
    <LTABLE (PURE) "Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday" "Sunday">>

<CONSTANT HAIRS
    <LTABLE (PURE) "black" "chestnut" "honey-blonde" "pink" "silver" "sky blue">>

;"Looks: what an outfit adds up to"
<CONSTANT LK-MIXED 0>
<CONSTANT LK-BOYISH 1>
<CONSTANT LK-CUTE 2>
<CONSTANT LK-ELEGANT 3>
<CONSTANT LK-COSPLAY 4>
<CONSTANT LK-PYJAMAS 5>

<CONSTANT LOOK-NAMES
    <LTABLE (PURE) "boyish" "cute" "elegant" "cosplay" "pyjamas">>

;"Slots"
<CONSTANT SL-TOP 1>
<CONSTANT SL-BOTTOM 2>
<CONSTANT SL-DRESS 3>
<CONSTANT SL-KNICKERS 4>
<CONSTANT SL-BRA 5>
<CONSTANT SL-HAIR 6>
<CONSTANT SL-NECK 7>
<CONSTANT SL-EARS 8>

<ROUTINE RAINY? ()
    <EQUAL? ,DAY 3 6>>

;"Friday is dry, but windy"
<ROUTINE WINDY? ()
    <==? ,DAY 5>>

<ROUTINE OUTDOORS? ()
    <EQUAL? ,HERE ,HEIGHTS ,ALLEY ,MAIN-STREET ,LOWER-STREET ,PARK ,STATION-ROAD>>

;"Prints a sum kept in hundreds as yen, with a thousands comma"
<ROUTINE PRINT-YEN (HUNDREDS "AUX" THOU REST)
    <SET REST <MOD .HUNDREDS 10>>
    <SET THOU </ .HUNDREDS 10>>
    <COND (<0? .HUNDREDS> <TELL "no money at all">)
          (<0? .THOU> <TELL N .REST "00 yen">)
          (T <TELL N .THOU "," N .REST "00 yen">)>>

;"==========================================================================="
;" Status line: room, day and time, money, score"
;"==========================================================================="

<CONSTANT SHORT-DAYS
    <LTABLE (PURE) "Mon" "Tue" "Wed" "Thu" "Fri" "Sat" "Sun">>

;"The clock, in minutes after midnight, worked out from the phase of the day:
  morning is 8 am; the day runs 9 am to 6 pm (60 turns), the evening 6 pm to
  9 pm (30 turns), and the night 9 pm to midnight (40 turns). Rounded down to
  five minutes, so it doesn't tick oddly."
<ROUTINE CLOCK-MINUTES ("AUX" M)
    <COND (<==? ,PHASE ,PH-MORNING> <SET M 480>)
          (<==? ,PHASE ,PH-DAY> <SET M <+ 540 <* ,PHASE-TURNS 9>>>)
          (<==? ,PHASE ,PH-EVENING> <SET M <+ 1080 <* ,PHASE-TURNS 6>>>)
          (T <SET M <+ 1260 </ <* ,PHASE-TURNS 9> 2>>>)>
    <COND (<G? .M 1439> <SET M 1439>)>
    <- .M <MOD .M 5>>>

<ROUTINE PRINT-CLOCK ("AUX" M H)
    <SET M <CLOCK-MINUTES>>
    <SET H </ .M 60>>
    <SET M <MOD .M 60>>
    <COND (<0? <MOD .H 12>> <TELL "12">)
          (T <TELL N <MOD .H 12>>)>
    <TELL ":">
    <COND (<L? .M 10> <TELL "0">)>
    <TELL N .M>
    <COND (<L? .H 12> <TELL " am">) (T <TELL " pm">)>>

<ROUTINE PRINT-STATUS-DAY ("AUX" D)
    <SET D ,DAY>
    <COND (<G? .D 7> <SET D 7>)>
    <TELL <GET ,SHORT-DAYS .D> " ">
    <PRINT-CLOCK>>

;"Money, short form: 3,000 yen"
<ROUTINE PRINT-STATUS-YEN ("AUX" (Y ,YEN))
    <COND (<0? .Y> <TELL "0 yen">)
          (<L? .Y 10> <TELL N .Y "00 yen">)
          (T <TELL N </ .Y 10> "," N <MOD .Y 10> "00 yen">)>>

<STATUS-LINE-SECTION HMD-DAY
    (JUSTIFY LEFT)
    (WIDTH 14)
    (CONTENT <PRINT-STATUS-DAY>)>

<STATUS-LINE-SECTION HMD-YEN
    (JUSTIFY LEFT)
    (WIDTH 12)
    (CONTENT <PRINT-STATUS-YEN>)>

<STATUS-LINE-SECTION HMD-SCORE
    (JUSTIFY LEFT)
    (WIDTH 10)
    (CONTENT <TELL "Score: " N ,SCORE>)>

;"Wide screens get everything; narrower ones drop the score, then the money"
<STATUS-LINE HMD
    (WHEN <G=? .WIDTH 70>)
    (SECTION LOCATION)
    (SECTION HMD-DAY)
    (SECTION HMD-YEN)
    (SECTION HMD-SCORE)>

<STATUS-LINE HMD
    (WHEN <AND <G=? .WIDTH 56> <L? .WIDTH 70>>)
    (SECTION LOCATION)
    (SECTION HMD-DAY)
    (SECTION HMD-YEN)>

<STATUS-LINE HMD
    (WHEN <L? .WIDTH 56>)
    (SECTION LOCATION)
    (SECTION HMD-DAY)>

;"==========================================================================="
;" Verbs"
;"==========================================================================="

;"Let WEAR and TAKE OFF handle several garments at once (WEAR HOODIE AND SKIRT).
  These are defined after the library's versions, so the parser prefers them."
<SYNTAX WEAR OBJECT (FIND WEARBIT) (MANY HAVE TAKE) = V-WEAR>
<SYNTAX PUT ON OBJECT (FIND WEARBIT) (MANY HAVE TAKE) = V-WEAR>
<SYNTAX UNWEAR OBJECT (FIND WORNBIT) (MANY HAVE HELD CARRIED) = V-UNWEAR>
<SYNTAX TAKE OFF OBJECT (FIND WORNBIT) (MANY HAVE HELD CARRIED) = V-UNWEAR>

<SYNTAX TALK TO OBJECT (FIND PERSONBIT) = V-TALK-TO>
<SYNTAX TALK WITH OBJECT (FIND PERSONBIT) = V-TALK-TO>
<VERB-SYNONYM TALK CHAT SPEAK>
<SYNTAX GREET OBJECT (FIND PERSONBIT) = V-TALK-TO>
<SYNTAX HELLO OBJECT (FIND PERSONBIT) = V-TALK-TO>
<VERB-SYNONYM HELLO HI>
<SYNTAX HELLO = V-HELLO>
<SYNTAX GOODBYE = V-GOODBYE>
<VERB-SYNONYM GOODBYE BYE>

<ROUTINE V-HELLO ()
    <TELL "Hello, yourself. (Say hello TO someone, or \"KENJI, HELLO\".)" CR>>

<ROUTINE V-GOODBYE ()
    <TELL "There's nobody to say goodbye to." CR>>

;"Infocom-style orders: \"KENJI, HELLO\" and \"KENJI, TELL ME ABOUT THE TANUKI\"
  become TALK TO KENJI and ASK KENJI ABOUT THE TANUKI. Called from each
  person's action routine when that person is the WINNER."
<ROUTINE ORDER (WHO)
    <COND (<OR <VERB? HELLO>
               <AND <VERB? TALK-TO> <==? ,PRSO ,PLAYER>>>
           <SETG WINNER ,PLAYER>
           <PERFORM ,V?TALK-TO .WHO>)
          (<AND <VERB? TELL-ABOUT ASK-ABOUT> <==? ,PRSO ,PLAYER>>
           <SETG WINNER ,PLAYER>
           <COND (<EQUAL? ,PRSI ,TRUTH ,FEELINGS>
                  <TELL D .WHO " looks at you. \"About what?\"" CR>)
                 (T <PERFORM ,V?ASK-ABOUT .WHO ,PRSI>)>)
          (<VERB? GOODBYE>
           <SETG WINNER ,PLAYER>
           <TELL "\"See you,\" says " D .WHO "." CR>)
          (T
           <SETG WINNER ,PLAYER>
           <TELL D .WHO " gives you a funny look. (Try \"" D .WHO ", hello\" or \"" D .WHO ", tell me about the tanuki\".)" CR>)>
    <RTRUE>>

<ROUTINE V-TALK-TO ()
    <COND (<FSET? ,PRSO ,PERSONBIT> <TELL D ,PRSO " nods at you, politely." CR>)
          (T <TELL "It doesn't answer." CR>)>>

<SYNTAX ASK OBJECT (FIND PERSONBIT) ABOUT OBJECT = V-ASK-ABOUT>

<ROUTINE V-ASK-ABOUT ()
    <COND (<FSET? ,PRSO ,PERSONBIT>
           <TELL D ,PRSO " thinks about it, and shrugs." CR>)
          (T <TELL "It doesn't answer." CR>)>>

<SYNTAX CONFESS TO OBJECT (FIND PERSONBIT) = V-CONFESS>
<SYNTAX CONFESS = V-CONFESS-WHO>

<ROUTINE V-CONFESS-WHO ()
    <TELL "To whom? (CONFESS TO someone.)" CR>>

<SYNTAX KISS OBJECT (FIND PERSONBIT) = V-KISS>

<ROUTINE V-KISS ()
    <TELL "You'd better not." CR>>

<SYNTAX BUY OBJECT = V-BUY>
<VERB-SYNONYM BUY PURCHASE>

<ROUTINE V-BUY ()
    <TELL "That's not for sale." CR>>

<SYNTAX WORK = V-WORK>

<SYNTAX SLEEP = V-SLEEP>
<SYNTAX SLEEP IN OBJECT = V-SLEEP>
<SYNTAX SWALLOW OBJECT (HAVE HELD CARRIED) = V-EAT>

<SYNTAX WAIT FOR OBJECT = V-WAIT-FOR>
<SYNTAX WAIT UNTIL OBJECT = V-WAIT-FOR>
<SYNTAX WAIT TILL OBJECT = V-WAIT-FOR>

<SYNTAX DIARY = V-DIARY>
<VERB-SYNONYM DIARY JOURNAL NOTES TIME>

<SYNTAX HELP = V-HELP>
<VERB-SYNONYM HELP HINT HINTS>

<SYNTAX TURN OBJECT = V-TURN-IT>
<SYNTAX PRESS OBJECT (TOUCH) = V-PUSH>

<SYNTAX PLAY OBJECT = V-PLAY>
<SYNTAX PLAY WITH OBJECT = V-PLAY>

<SYNTAX SIT = V-SIT>
<SYNTAX SIT DOWN OBJECT (FIND KLUDGEBIT) = V-SIT>
<SYNTAX SIT IN OBJECT = V-SIT-ON>
<SYNTAX SIT ON OBJECT = V-SIT-ON>
<SYNTAX SIT AT OBJECT = V-SIT-ON>
<SYNTAX SIT DOWN IN OBJECT = V-SIT-ON>
<SYNTAX SIT DOWN ON OBJECT = V-SIT-ON>

<ROUTINE V-SIT ()
    <COND (<==? ,HERE ,LECTURE-HALL> <SIT-IN-SEAT>)
          (<==? ,HERE ,YOUR-ROOM> <TELL "You sit on the edge of the bed for a minute, looking at the dresser. The dresser looks back." CR>)
          (<==? ,HERE ,FLAT> <TELL "You sit on a cushion at the low table. Mika's toast crumbs are everywhere." CR>)
          (<==? ,HERE ,MAID-CAFE> <TELL "You sit at a little table with a lace cloth. A maid puts down a menu with a heart on it. (You could BUY OMURICE.)" CR>)
          (<==? ,HERE ,CAFETERIA> <TELL "You sit on a plastic chair at one of the long tables. (You could BUY CURRY.)" CR>)
          (<==? ,HERE ,PARK> <TELL "You sit on a bench under the cherry trees, and petals settle in your hair." CR>)
          (<==? ,HERE ,ARCADE> <TELL "You slide into a seat at the STARFALL: ARENA cabinet. (PLAY it?)" CR>)
          (<==? ,HERE ,CHEM-LAB> <TELL "You perch on a lab stool. Kuroda looks at you as if you were an unlabelled flask." CR>)
          (T <TELL "There's nowhere good to sit here." CR>)>>

<ROUTINE V-SIT-ON ()
    <COND (<==? ,PRSO ,SEAT> <SIT-IN-SEAT>)
          (<EQUAL? ,PRSO ,TOILET> <USE-LOO>)
          (<==? ,PRSO ,BATHTUB> <PERFORM ,V?ENTER ,BATHTUB>)
          (<EQUAL? ,PRSO ,BED ,CABINET> <V-SIT>)
          (<FSET? ,PRSO ,PERSONBIT> <TELL "That would be a very forward way to make friends." CR>)
          (T <TELL "You can't sit on " T ,PRSO "." CR>)>>

;"Which lecture you last sat down for: day * 2, plus 1 for the afternoon one"
<GLOBAL SAT-LECTURE 0>

<ROUTINE SIT-IN-SEAT ("AUX" (L <+ <* ,DAY 2> <AFTERNOON-LECTURE?>>))
    <COND (<N==? ,HERE ,LECTURE-HALL> <TELL "Your seat is in the lecture hall." CR>)
          (<==? ,SAT-LECTURE .L>
           <TELL "You're in your seat already, more or less. ">
           <COND (<1? <AFTERNOON-LECTURE?>> <TELL "Professor Hayashi has moved on to another whiteboard." CR>)
                 (T <TELL "Dr. Ishida is still going." CR>)>)
          (T
           <SETG SAT-LECTURE .L>
           <COND (<AND ,ESSAY-DONE <NOT ,ESSAY-HANDED> <IN? ,ESSAY ,PLAYER> <0? <AFTERNOON-LECTURE?>>>
                  <SETG ESSAY-HANDED T>
                  <REMOVE ,ESSAY>
                  <TELL "On your way in, you put Kenta's essay on Dr. Ishida's desk. He picks it up, reads the last line, and looks at you over it for slightly too long. \"Tell your cousin,\" he says, \"that this is the best thing he has written.\"" CR CR>)>
           <TELL "You slide into your usual seat in the fourth row, the one with FRAG scratched into the desk, which you did in first term and have never admitted to.">
           <COND (<AND <IN? ,KENJI ,HERE> <IN? ,YUI ,HERE> <1? <AFTERNOON-LECTURE?>>>
                  <TELL " Kenji is on your left, already slumped; Yui is on your right, already taking notes in three colours. For an hour Professor Hayashi takes you through limits, gently and without mercy. Kenji draws a graph that tends towards a cartoon of Hayashi as x approaches infinity. Yui underlines \"epsilon\" in green, then in pink, to be safe.">)
                 (<AND <IN? ,KENJI ,HERE> <IN? ,YUI ,HERE>>
                  <TELL " Kenji is on your left, already slumped; Yui is on your right, already taking notes in three colours. For a while the three of you listen to Dr. Ishida explain the decline of the Roman Empire by way of his own allotment.">)
                 (<IN? ,KENJI ,HERE> <TELL " Kenji is on your left, already slumped.">)
                 (<IN? ,YUI ,HERE> <TELL " Yui is on your right, already taking notes in three colours.">)>
           <CRLF>)>>

<SYNTAX USE OBJECT = V-USE>

<ROUTINE V-USE ()
    <TELL "You'll have to be more specific about what to do with " T ,PRSO "." CR>>

<ROUTINE V-PLAY ()
    <TELL "You can't play " T ,PRSO "." CR>>

<SYNTAX MOE = V-MOE>
<SYNTAX MOE OBJECT = V-MOE>

<OBJECT KYUN
    (IN GLOBAL-OBJECTS)
    (DESC "moe kyun")
    (SYNONYM KYUN)
    (ADJECTIVE MOE)
    (FLAGS NARTICLEBIT NDESCBIT)>

<ROUTINE V-MOE ()
    <COND (<AND <==? ,HERE ,MAID-CAFE> ,AUDITION <NOT ,MAID-HIRED>>
           <SETG MAID-HIRED T>
           <TELL "You make a heart with your hands, hold it in front of your chest, and say it, from the diaphragm: \"Moe moe KYUN!\"" CR CR>
           <TELL "The cafe goes quiet. A salaryman drops his spoon. Chouchou presses a hand to his heart." CR CR>
           <TELL "\"Honey,\" he says, \"you SPARKLE. Hired. Five till nine, any evening but Sunday, and say WORK when you're in your apron.\"" CR>
           <COND (<IN? ,YUI ,HERE> <TELL CR "Behind the counter, Yui has hidden her entire face in a menu." CR>)>)
          (<==? ,HERE ,MAID-CAFE>
           <TELL "\"Moe moe KYUN!\" The regulars applaud politely." CR>)
          (T
           <TELL "You make a heart with your hands and say \"Moe moe kyun.\" Everyone nearby finds somewhere else to look." CR>)>>

<ROUTINE V-TURN-IT ()
    <TELL "Nothing happens." CR>>

<ROUTINE V-HELP ()
    <TELL "Sakuragaoka, a university town, the last week of April. A week ago, walking home at two in the morning in the rain, you bought a pink sweet from a capsule machine that had never been in that alley before, and you woke up a girl. Your big sister Mika took it very well." CR CR>
    <TELL "By midnight on Sunday, under the full moon, you must decide which of you to be. To have a choice at all, you'll need the cure." CR CR>
    <TELL "Useful commands: TALK TO someone, ASK someone ABOUT something, TELL someone ABOUT something (THE TRUTH, for instance), GIVE, BUY, WEAR, WORK, SLEEP, WAIT FOR EVENING (or NIGHT), CONFESS TO someone, and DIARY, which tells you the day, your money and what you know. You can only change clothes at home, in the ladies', or in a shop's fitting room, and to leave the flat you need knickers and a bra on as well as your outer clothes. You can also talk to people the Infocom way: KENJI, HELLO or YUI, TELL ME ABOUT THE TANUKI." CR>>

;"==========================================================================="
;" Time"
;"==========================================================================="

<ROUTINE GO ()
    <INIT-STATUS-LINE HMD>
    <CRLF>
    <TELL "Sakuragaoka, a university town, April. You're a first-year at Sakuragaoka University, living in your big sister Mika's flat while your parents work abroad, and you are very good at exactly one nerdy thing: you are the best tank in Starfall Online, and your best friend Kenji, who heals you, has the screenshots to prove it." CR CR>
    <TELL "Last Sunday night, walking home in the rain, you found a capsule-toy machine in an alley that wasn't there the day before: MIRACLE GACHA, A NEW YOU, one hundred yen. You turned the handle. The capsule had a pink sweet in it. It was two in the morning and you were hungry." CR CR>
    <TELL "You woke up a girl." CR CR>
    <TELL "Mika screamed, and then her eyes went very bright: she always wanted a little sister. She has spent the week calling in sick for you and filling your dresser with her old clothes. Today, she says, you go back to lectures." CR CR>
    <V-VERSION>
    <CRLF>
    <TELL "*** " <GET ,DAY-NAMES 1> " ***" CR CR>
    <SETG HERE ,YOUR-ROOM>
    <MOVE ,PLAYER ,HERE>
    <FSET ,PYJAMAS ,WORNBIT>
    <PLACE-PEOPLE>
    <V-LOOK>
    <QUEUE I-CLOCK -1>
    <MAIN-LOOP>>

<ROUTINE I-CLOCK ("AUX" (R <>))
    <PERIOD-TICK>
    <COND (<AND <RAINY?> <OUTDOORS?> <NOT ,SOAKED> <NOT <IN? ,UMBRELLA ,PLAYER>>>
           <SETG SOAKED T>
           <CRLF>
           <TELL "The rain finds you in a few steps: down your collar, into your shoes, through everything you're wearing. You are soaked." CR>)>
    <SETG TURNS <+ ,TURNS 1>>
    <COND (<MIKA-BOWS> <SET R T>)>
    <COND (<MIKA-QUIET> <SET R T>)>
    <COND (<GUST> <SET R T>)>
    <COND (<==? ,PHASE ,PH-MORNING> <RETURN .R>)>
    <SETG PHASE-TURNS <+ ,PHASE-TURNS 1>>
    ;"A lecture starting or ending interrupts WAIT"
    <COND (<CHECK-LECTURES> <SET R T>)>
    <COND (<==? ,PHASE ,PH-DAY>
           <COND (<==? ,PHASE-TURNS 60> <CRLF> <SET-PHASE ,PH-EVENING>)>)
          (<==? ,PHASE ,PH-EVENING>
           <COND (<==? ,PHASE-TURNS 30> <CRLF> <SET-PHASE ,PH-NIGHT>)>)
          (<==? ,PHASE ,PH-NIGHT>
           <COND (<==? ,PHASE-TURNS 25>
                  <CRLF>
                  <TELL "Your phone buzzes. Mika: \"where ARE you. it's late. come home.\"" CR>)
                 (<==? ,PHASE-TURNS 40>
                  <CRLF>
                  <TELL "You're yawning so hard your eyes water. You trudge home through the empty streets." CR CR>
                  <COND (<==? ,DAY 7> <GO-HOME-QUIETLY> <MIDNIGHT-SCENE>)
                        (T <GO-HOME-QUIETLY> <NEW-DAY>)>)>)>
    .R>

<ROUTINE GO-HOME-QUIETLY ()
    <SETG HERE ,YOUR-ROOM>
    <MOVE ,PLAYER ,YOUR-ROOM>>

<ROUTINE SET-PHASE (P)
    <SETG PHASE .P>
    <SETG PHASE-TURNS 0>
    <COND (<==? .P ,PH-EVENING>
           <COND (<RAINY?> <TELL "The light goes grey, then greyer. It's evening, and still raining." CR>)
                 (T <TELL "The sun goes down behind the cherry trees, and the sky goes pink, then lilac. It's evening." CR>)>)
          (<==? .P ,PH-NIGHT>
           <TELL "It's dark now, and gone nine o'clock.">
           <COND (<RAINY?> <TELL " The rain hisses under the streetlights.">)>
           <CRLF>)>
    <PLACE-PEOPLE>
    <COND (<AND <==? .P ,PH-NIGHT> <==? ,DAY 7> <==? ,HERE ,PARK>>
           <LANTERN-SCENE>)>>

<ROUTINE PLACE-PEOPLE ("AUX" (WEEKDAY <L=? ,DAY 5>))
    ;"Mika: home except in the daytime, when she's at Petal Boutique"
    <COND (<AND <==? ,DAY 7> <G=? ,PHASE ,PH-EVENING>> <MOVE ,MIKA ,PARK>)
          (<AND <==? ,PHASE ,PH-DAY> <L=? ,DAY 6>> <MOVE ,MIKA ,PETAL>)
          (<==? ,PHASE ,PH-DAY> <REMOVE ,MIKA>)
          (T <MOVE ,MIKA ,FLAT>)>
    ;"Kenji: lectures on weekdays, the park on Saturday, the arcade in the evenings
      (except Thursday, which is Raid Night), and Sakura Night on Sunday"
    <COND (<AND <==? ,DAY 7> <G=? ,PHASE ,PH-EVENING>> <MOVE ,KENJI ,PARK>)
          (<AND <LECTURE-ON?> .WEEKDAY> <MOVE ,KENJI ,LECTURE-HALL>)
          (<AND <LUNCHTIME?> .WEEKDAY> <MOVE ,KENJI ,CAFETERIA>)
          (<AND <==? ,PHASE ,PH-DAY> .WEEKDAY> <MOVE ,KENJI ,CAMPUS>)
          (<AND <==? ,PHASE ,PH-DAY> <==? ,DAY 6>> <MOVE ,KENJI ,PARK>)
          (<AND <==? ,PHASE ,PH-EVENING> <N==? ,DAY 4>> <MOVE ,KENJI ,ARCADE>)
          (T <REMOVE ,KENJI>)>
    ;"Yui: the same days, but on Wednesday, Friday and Saturday evenings she is
      a maid at Ribbon Maid Cafe, and would die if her friends knew"
    <COND (<AND <==? ,DAY 7> <G=? ,PHASE ,PH-EVENING>> <MOVE ,YUI ,PARK>)
          (<AND <LECTURE-ON?> .WEEKDAY> <MOVE ,YUI ,LECTURE-HALL>)
          (<AND <LUNCHTIME?> .WEEKDAY> <MOVE ,YUI ,CAFETERIA>)
          (<AND <==? ,PHASE ,PH-DAY> .WEEKDAY> <MOVE ,YUI ,CAMPUS>)
          (<AND <==? ,PHASE ,PH-DAY> <==? ,DAY 6>> <MOVE ,YUI ,PARK>)
          (<AND <==? ,PHASE ,PH-EVENING> <EQUAL? ,DAY 3 5 6>> <MOVE ,YUI ,MAID-CAFE>)
          (T <REMOVE ,YUI>)>
    <COND (<EQUAL? ,PHASE ,PH-DAY ,PH-EVENING> <MOVE ,CHOUCHOU ,MAID-CAFE>)
          (T <REMOVE ,CHOUCHOU>)>
    <COND (<AND <L=? ,DAY 6> <EQUAL? ,PHASE ,PH-DAY ,PH-EVENING>> <MOVE ,KANZAKI ,PETAL>)
          (T <REMOVE ,KANZAKI>)>
    <COND (<AND <==? ,PHASE ,PH-DAY> .WEEKDAY> <MOVE ,KURODA ,CHEM-LAB>)
          (T <REMOVE ,KURODA>)>
    <COND (<AND <L=? ,DAY 6> <EQUAL? ,PHASE ,PH-DAY ,PH-EVENING>> <MOVE ,SATO ,PHARMACY>)
          (T <REMOVE ,SATO>)>
    <COND (<EQUAL? ,PHASE ,PH-DAY ,PH-EVENING> <MOVE ,GORO ,SECOND-CHANCE>)
          (T <REMOVE ,GORO>)>
    <COND (<AND <RAINY?> <==? ,PHASE ,PH-NIGHT>>
           <MOVE ,GACHA ,ALLEY>
           <MOVE ,NEWYOU-BUTTON ,ALLEY>
           <MOVE ,RETURN-BUTTON ,ALLEY>
           <COND (<G=? ,CURE 4> <MOVE ,PON ,ALLEY>)>)
          (T <REMOVE ,GACHA> <REMOVE ,NEWYOU-BUTTON> <REMOVE ,RETURN-BUTTON> <REMOVE ,PON>)>>

<ROUTINE NEW-DAY ("AUX" G)
    <SETG DAY <+ ,DAY 1>>
    <SETG PHASE ,PH-MORNING>
    <SETG PHASE-TURNS 0>
    <SETG SOAKED <>>
    ;"Everything you own goes back in the dresser; you wake in your pyjamas"
    <DO (I 1 ,NGARMENTS)
        <SET G <GET ,GARMENTS .I>>
        <COND (<0? <GETP .G ,P?PRICE>>
               <FCLEAR .G ,WORNBIT>
               <MOVE .G ,DRESSER>)>>
    <MOVE ,PYJAMAS ,PLAYER>
    <FSET ,PYJAMAS ,WORNBIT>
    <TELL "You fall asleep the moment your head touches the pillow." CR CR>
    <TELL "*** " <GET ,DAY-NAMES ,DAY> " ***" CR CR>
    <COND (<WINDY?>
           <TELL "The wind is rattling the window in its frame, and the cherry tree outside is thrashing about like it's at a concert. Mika, passing your door: \"Windy! If you wear a skirt today, hold onto it.\"" CR CR>)
          (<RAINY?>
           <TELL "Rain drums on the window. Down in the street, umbrellas bob past like jellyfish." CR CR>)
          (<==? ,DAY 7>
           <TELL "The sky is clear and blue, and there are petals on your windowsill. Tonight is Sakura Night, and at midnight the moon is full." CR CR>)
          (T
           <TELL "Sunlight through the curtains, and the smell of Mika burning toast." CR CR>)>
    <TANUKI-SIGN>
    <PERIOD-MORNING>
    <PLACE-PEOPLE>
    <V-LOOK>>

;"Each morning, a small sign that the tanuki is keeping an eye on you"
<ROUTINE TANUKI-SIGN ()
    <COND (<==? ,DAY 2>
           <TELL "There's something in the pocket of your pyjamas: a single green leaf, folded in half, the kind tanuki put on their heads in the old stories. You didn't put it there. The window was shut." CR CR>)
          (<==? ,DAY 3>
           <TELL "There are small muddy pawprints across your windowsill. On the inside of the glass. Three floors up. Mika comes in to look, says \"Oh, how SWEET, he visits!\" and is no help at all." CR CR>)
          (<==? ,DAY 4>
           <TELL "On your desk, weighed down with an energy-drink can, is a slip of paper in old-fashioned brushwork: EVEN MONKEYS FALL FROM TREES. Underneath, where a signature would go, is a pawprint." CR CR>)
          (<==? ,DAY 5>
           <TELL "On the doormat, when Mika opens the door for the milk, is a can of melon soda, still cold, from a brand you've never seen: a tanuki in a straw hat on the label, and, in small print, BEST BEFORE THE FULL MOON. Mika drinks it before you can stop her. \"Delicious,\" she says. \"Tell him thank you.\"" CR CR>)
          (<==? ,DAY 6>
           <TELL "Another slip of paper on your desk, in the same brushwork: FALL DOWN SEVEN TIMES, GET UP EIGHT. And under it, smaller, as if added later: IT IS ONLY A COAT. WHY IS EVERYONE SO WORRIED ABOUT THE COAT. Then a pawprint." CR CR>)
          (<==? ,DAY 7>
           <TELL "On your pillow, when you lift your head, is one perfect pink petal, and a leaf, side by side, as if somebody couldn't decide which to leave and left both." CR CR>)>>

<ROUTINE V-SLEEP ()
    <COND (<N==? ,HERE ,YOUR-ROOM>
           <TELL "Not here. Your bed's at home." CR>)
          (<L? ,PHASE ,PH-EVENING>
           <TELL "It's the middle of the day. Mika would drag you out of bed by your ankles." CR>)
          (<==? ,DAY 7>
           <COND (,MIDNIGHT <CHOOSE-GIRL>)
                 (T <MIDNIGHT-SCENE>)>)
          (<MIRROR-SCENE?>
           <MIRROR-SCENE>
           <CRLF>
           <NEW-DAY>)
          (T <NEW-DAY>)>>

<ROUTINE V-WAIT-FOR ()
    <COND (<==? ,PRSO ,EVENING-TOPIC>
           <COND (<G=? ,PHASE ,PH-EVENING> <TELL "It's already evening." CR>)
                 (<==? ,PHASE ,PH-MORNING>
                  <TELL "Not at home in the morning: Mika would never let you skip the day. Go out first." CR>)
                 (T
                  <TELL "You let the afternoon drift by like petals on the river." CR CR>
                  <SET-PHASE ,PH-EVENING>)>)
          (<OR <==? ,PRSO ,NIGHT-TOPIC>
               <AND <==? ,PRSO ,FESTIVAL> <==? ,DAY 7>>>
           <COND (<G=? ,PHASE ,PH-NIGHT> <TELL "It's already night." CR>)
                 (<==? ,PHASE ,PH-MORNING>
                  <TELL "Not at home in the morning: Mika would never let you skip the day. Go out first." CR>)
                 (T
                  <TELL "You let the hours drift by." CR CR>
                  <COND (<==? ,PHASE ,PH-DAY> <SET-PHASE ,PH-EVENING> <CRLF>)>
                  <SET-PHASE ,PH-NIGHT>)>)
          (<==? ,PRSO ,FESTIVAL>
           <TELL "Sakura Night is Sunday. You'll have to live through the days in between." CR>)
          (<==? ,PRSO ,MIDNIGHT-TOPIC>
           <COND (<AND <==? ,DAY 7> <G=? ,PHASE ,PH-EVENING>>
                  <COND (<N==? ,HERE ,YOUR-ROOM>
                         <TELL "You walk home through the petals. Mika's light is on." CR CR>
                         <GO-HOME-QUIETLY>)>
                  <COND (,MIDNIGHT <CHOOSE-GIRL>) (T <MIDNIGHT-SCENE>)>)
                 (T <TELL "Midnight comes when it comes. On Sunday, it's the one that matters. Go home and SLEEP to end the day." CR>)>)
          (<==? ,PRSO ,MORNING-TOPIC>
           <TELL "Go home and SLEEP." CR>)
          (T <TELL "You wait, but nothing changes." CR>)>>

<ROUTINE V-DIARY ()
    <TELL "It's " <GET ,WEEKDAYS ,DAY> ", ">
    <COND (<==? ,PHASE ,PH-MORNING> <TELL "morning">)
          (<==? ,PHASE ,PH-DAY> <TELL "daytime">)
          (<==? ,PHASE ,PH-EVENING> <TELL "evening">)
          (T <TELL "night">)>
    <COND (<RAINY?> <TELL ", and raining">)>
    <TELL ". Sakura Night is ">
    <COND (<==? ,DAY 7> <TELL "tonight">) (T <TELL "on Sunday">)>
    <TELL ", and the full moon is at midnight after it. You have ">
    <PRINT-YEN ,YEN>
    <TELL "." CR CR>
    <COND (<==? ,CURE 0>
           <TELL "- The pink capsule that did this says MIRACLE GACHA, with a drawing of a winking tanuki. Someone clever might know what was in it." CR>)
          (<==? ,CURE 1>
           <TELL "- Professor Kuroda is analysing the capsule. Come back to the chemistry lab tomorrow." CR>)
          (<==? ,CURE 2>
           <TELL "- Kuroda: \"It isn't chemistry. It's folklore.\" Ask someone old about the TANUKI." CR>)
          (<==? ,CURE 3>
           <TELL "- Mrs. Sato: on rainy nights, the old tanuki of Sakuragaoka sets up his machine in Tanuki Alley, after nine. Your old self costs ten thousand yen. And it has to be by the full moon." CR>)
          (T
           <TELL "- You have the blue capsule. It only works at midnight under the full moon, on the 26th: the night of Sakura Night." CR>)>
    <COND (<AND <G=? ,CURE 3> <L? ,CURE 4>>
           <TELL "- ">
           <RAIN-FORECAST>
           <CRLF>)>
    <COND (,HIRED
           <TELL "- You work at SunnyMart, five till nine, any evening but Sunday. ">
           <COND (<==? ,WORKED-DAY ,DAY> <TELL "You've done today's shift." CR>)
                 (T <TELL "Eleven hundred yen an hour." CR>)>)
          (T <TELL "- You need money. Mika says Mr. Tanaka at SunnyMart hires anyone who can smile." CR>)>
    <COND (,DATE
           <TELL "- Sakura Night: you're meeting " D ,DATE " at the park." CR>)>>

<ROUTINE RAIN-FORECAST ()
    <TELL "Rain forecast: ">
    <COND (<L=? ,DAY 3> <TELL "Wednesday and Saturday (Friday dry, but very windy)">)
          (<L=? ,DAY 5> <TELL "Saturday">)
          (<==? ,DAY 6> <TELL "tonight, and then not again before the moon">)
          (T <TELL "none">)>
    <TELL ". The machine comes out on rainy nights, after nine.">>

;"==========================================================================="
;" Topics: things to ask and tell people about"
;"==========================================================================="

<ROUTINE TOPIC-GENERIC (TBL "AUX" (MAX <GETB .TBL 0>) O ASKING)
    <SET ASKING <EQUAL? ,P-V-WORD ,W?ASK ,W?TELL ,W?WAIT>>
    <DO (I 1 .MAX) (END <RFALSE>)
        <SET O <GET/B .TBL .I>>
        <COND (.ASKING
               <COND (<IN? .O ,GLOBAL-OBJECTS> <RETURN .O>)>)
              (<NOT <IN? .O ,GLOBAL-OBJECTS>> <RETURN .O>)>>>

<ROUTINE TOPIC-F ()
    <COND (<VERB? ASK-ABOUT TELL-ABOUT WAIT-FOR> <RFALSE>)
          (<AND <==? ,PRSO ,FESTIVAL> <==? ,DAY 7> <==? ,HERE ,PARK>>
           <COND (,LANTERNS-LIT
                  <TELL "Hundreds of paper lanterns float down the river, pink and gold, carrying everybody's wishes out to sea." CR>)
                 (T <TELL "The lanterns go on the river at nine." CR>)>)
          (T <TELL "That's something to ASK or TELL people about." CR>)>>

<OBJECT TRUTH
    (IN GLOBAL-OBJECTS)
    (DESC "the truth")
    (SYNONYM TRUTH SECRET)
    (ADJECTIVE WHOLE)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT TANUKI-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "the tanuki")
    (SYNONYM TANUKI LEGEND FOLKLORE)
    (FLAGS NARTICLEBIT)
    (GENERIC TOPIC-GENERIC)
    (ACTION TOPIC-F)>

<OBJECT CAPSULE-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "the capsule")
    (SYNONYM CAPSULE SWEET MACHINE GACHA)
    (ADJECTIVE PINK BLUE GACHA)
    (FLAGS NARTICLEBIT)
    (GENERIC TOPIC-GENERIC)
    (ACTION TOPIC-F)>

<OBJECT JOB-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "a job")
    (SYNONYM JOB WORK SHIFT MONEY)
    (ADJECTIVE PART-TIME)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT FESTIVAL
    (IN GLOBAL-OBJECTS)
    (DESC "Sakura Night")
    (SYNONYM FESTIVAL LANTERNS LANTERN HANAMI)
    (ADJECTIVE SAKURA)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT NIGHT-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "the night")
    (SYNONYM NIGHT DARK LATE NINE)
    (ADJECTIVE SAKURA)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT EVENING-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "the evening")
    (SYNONYM EVENING DUSK SUNSET FIVE)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT MIDNIGHT-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "midnight")
    (SYNONYM MIDNIGHT MOON)
    (ADJECTIVE FULL)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT MORNING-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "the morning")
    (SYNONYM MORNING TOMORROW DAWN)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT RAIN-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "the rain")
    (SYNONYM RAIN WEATHER FORECAST)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT GAME-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "Starfall Online")
    (SYNONYM STARFALL GAME RAID GAMES)
    (ADJECTIVE STARFALL ONLINE)
    (FLAGS NARTICLEBIT)
    (GENERIC TOPIC-GENERIC)
    (ACTION TOPIC-F)>

<OBJECT FEELINGS
    (IN GLOBAL-OBJECTS)
    (DESC "your feelings")
    (SYNONYM FEELINGS LOVE CRUSH HEART)
    (ADJECTIVE MY)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT KENTA-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "Kenta")
    (SYNONYM KENTA COUSIN)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

;"==========================================================================="
;" Clothes"
;"==========================================================================="

<CONSTANT GARMENTS
    <LTABLE TEE HOODIE JEANS BLOUSE PLEATED LONG-SKIRT SUNDRESS LBD BUNNY-TEE GOWN
            BRIEFS BOW-BRIEFS STRIPES BOYSHORTS SPORTS-BRA WHITE-BRA PINK-BRA
            LACE-BRA LACE-KNICKERS SLIP-DRESS PERIOD-KNICKERS
            MOCHI-KNICKERS BOW-BANDEAU BOW-SKIRT HAIR-BOW NECK-BOW
            MOCHI-BRA HEART-TEE HEART-SKIRT HEART-EARRINGS>>

;"A plain number: ZILF's DO takes a form as its end bound to be an exit test"
<CONSTANT NGARMENTS 30>

<ROUTINE CHANGING-OK? ()
    <EQUAL? ,HERE ,YOUR-ROOM ,SECOND-CHANCE ,LADIES ,PETAL ,BATHROOM>>

<ROUTINE WORN? (G)
    <AND <IN? .G ,PLAYER> <FSET? .G ,WORNBIT>>>

<ROUTINE WORN-IN-SLOT (S "AUX" G)
    <DO (I 1 ,NGARMENTS) (END <RFALSE>)
        <SET G <GET ,GARMENTS .I>>
        <COND (<AND <WORN? .G> <==? <GETP .G ,P?SLOT> .S>> <RETURN .G>)>>>

<ROUTINE OUTER-DRESSED? ()
    <OR <WORN-IN-SLOT ,SL-DRESS>
        <AND <WORN-IN-SLOT ,SL-TOP> <WORN-IN-SLOT ,SL-BOTTOM>>>>

<ROUTINE DRESSED? ()
    <AND <OUTER-DRESSED?> <WORN-IN-SLOT ,SL-KNICKERS> <WORN-IN-SLOT ,SL-BRA>>>

;"Whether two slots can't be worn at once: the same slot, or a dress with a top or bottom"
<ROUTINE CLASH? (A B)
    <OR <==? .A .B>
        <AND <==? .A ,SL-DRESS> <EQUAL? .B ,SL-TOP ,SL-BOTTOM>>
        <AND <==? .B ,SL-DRESS> <EQUAL? .A ,SL-TOP ,SL-BOTTOM>>>>

<ROUTINE OUTFIT-LOOK ("AUX" D TP B)
    <COND (<WORN? ,PYJAMAS> <RETURN ,LK-PYJAMAS>)>
    <COND (<SET D <WORN-IN-SLOT ,SL-DRESS>> <RETURN <GETP .D ,P?LOOK>>)>
    <SET TP <WORN-IN-SLOT ,SL-TOP>>
    <SET B <WORN-IN-SLOT ,SL-BOTTOM>>
    <COND (<AND .TP .B <==? <GETP .TP ,P?LOOK> <GETP .B ,P?LOOK>>>
           <GETP .TP ,P?LOOK>)
          (T ,LK-MIXED)>>

;"Somewhere to put what you take off"
<ROUTINE STASH (G)
    <FCLEAR .G ,WORNBIT>
    <COND (<==? ,HERE ,YOUR-ROOM> <MOVE .G ,DRESSER>)
          (T <MOVE .G ,PLAYER>)>>

<ROUTINE PUT-ON (G "AUX" S W WS (OFF <>))
    <SET S <GETP .G ,P?SLOT>>
    <COND (<WORN? ,PYJAMAS>
           <FCLEAR ,PYJAMAS ,WORNBIT>
           <COND (<==? ,HERE ,YOUR-ROOM> <MOVE ,PYJAMAS ,BED>)>)>
    <DO (I 1 ,NGARMENTS)
        <SET W <GET ,GARMENTS .I>>
        <COND (<AND <N==? .W .G> <WORN? .W>>
               <SET WS <GETP .W ,P?SLOT>>
               <COND (<CLASH? .S .WS>
                      <COND (<NOT .OFF> <TELL "You take off " T .W>)
                            (T <TELL " and " T .W>)>
                      <SET OFF T>
                      <STASH .W>)>)>>
    <COND (.OFF <TELL ", and put on " T .G "." CR>)
          (T <TELL "You put on " T .G "." CR>)>
    <MOVE .G ,PLAYER>
    <FSET .G ,WORNBIT>
    <COND (<AND <==? .S ,SL-BRA> <NOT ,BRA-ONCE> <N==? .G ,SPORTS-BRA>>
           <SETG BRA-ONCE T>
           <TELL CR "Getting it on is another matter. You put your arms through the straps, reach behind you, and fight the hooks for a full minute, elbows out like a chicken, until you remember what Mika showed you: hook it at the front, spin it round, pull it up, arms through. It works. You feel absurdly proud." CR>)>
    <COND (<AND <L=? .S ,SL-DRESS> <OUTER-DRESSED?>>
           <TELL "In the mirror: ">
           <DESCRIBE-LOOK>
           <CRLF>
           <COND (<AND <NOT ,DRESSED-ONCE> <N==? <OUTFIT-LOOK> ,LK-BOYISH>>
                  <SETG DRESSED-ONCE T>
                  <SETG SCORE <+ ,SCORE 5>>
                  <TELL CR "You turn to one side, and then the other. The girl in the mirror turns too. She looks, you have to admit, pretty good." CR>)>)>>

<ROUTINE DESCRIBE-LOOK ("AUX" L)
    <SET L <OUTFIT-LOOK>>
    <COND (<==? .L ,LK-MIXED> <TELL "a bit of this and a bit of that. Nothing quite goes with anything.">)
          (<==? .L ,LK-BOYISH> <TELL "your old clothes, hanging off you. Boyish, and comfy, and not fooling anyone.">)
          (<==? .L ,LK-CUTE> <TELL "cute. Undeniably, devastatingly cute.">)
          (<==? .L ,LK-ELEGANT> <TELL "elegant. You look like someone who owns a fountain pen.">)
          (<==? .L ,LK-COSPLAY> <TELL "Princess Seren of the Moonveil, healer of the Starfall, as you live and breathe.">)
          (T <TELL "pyjamas.">)>>

<ROUTINE GARMENT-F ("AUX" P)
    <COND (<SALE-CHECK> <RTRUE>)
          (<VERB? EXAMINE>
           <TELL <GETP ,PRSO ,P?GDESC>>
           <COND (<WORN? ,PRSO> <TELL " You're wearing it.">)>
           <CRLF>)
          (<VERB? WEAR>
           <COND (<WORN? ,PRSO> <TELL "You're already wearing it." CR>)
                 (<NOT <CHANGING-OK?>>
                  <TELL "Not here! You can change at home, in the ladies', or in a shop's fitting room." CR>)
                 (T <PUT-ON ,PRSO>)>
           <RTRUE>)
          (<AND <VERB? UNWEAR DROP> <WORN? ,PRSO> <NOT <CHANGING-OK?>>>
           <TELL "Not here!" CR>)
          (<AND <VERB? UNWEAR> <WORN? ,PRSO>>
           <STASH ,PRSO>
           <TELL "You take off " T ,PRSO "." CR>)>>

;"For anything with a PRICE (in hundreds): unsold until it's bought"
<ROUTINE SALE-CHECK ("AUX" P)
    <SET P <GETP ,PRSO ,P?PRICE>>
    <COND (<0? .P>
           <COND (<VERB? BUY> <TELL "It's yours already." CR> <RTRUE>)>
           <RFALSE>)
          (<VERB? BUY>
           <COND (<AND <==? ,HERE ,PETAL> <IN? ,MIKA ,HERE>>
                  <SET P </ <* .P 4> 5>>
                  <TELL "(Mika rings it up with her staff discount, twenty per cent off, and winks.)" CR>)>
           <COND (<NOT <OR <AND <==? ,HERE ,SUNNYMART> <IN? ,TANAKA ,HERE>>
                           <AND <==? ,HERE ,SECOND-CHANCE> <IN? ,GORO ,HERE>>
                           <AND <==? ,HERE ,PHARMACY> <IN? ,SATO ,HERE>>
                           <AND <==? ,HERE ,PETAL> <IN? ,KANZAKI ,HERE>>
                           <AND <==? ,HERE ,MAID-CAFE> <IN? ,CHOUCHOU ,HERE>>>>
                  <TELL "There's nobody at the till." CR>)
                 (<L? ,YEN .P>
                  <TELL "It's ">
                  <PRINT-YEN .P>
                  <TELL ", and you have ">
                  <PRINT-YEN ,YEN>
                  <TELL "." CR>)
                 (T
                  <SETG YEN <- ,YEN .P>>
                  <PUTP ,PRSO ,P?PRICE 0>
                  <MOVE ,PRSO ,PLAYER>
                  <TELL "You pay ">
                  <PRINT-YEN .P>
                  <TELL " for " T ,PRSO ". (You have ">
                  <PRINT-YEN ,YEN>
                  <TELL " left.)" CR>)>
           <RTRUE>)
          (<VERB? TAKE WEAR>
           <TELL "That's ">
           <PRINT-YEN .P>
           <TELL ". You'd have to BUY it." CR>
           <RTRUE>)
          (<VERB? EXAMINE>
           <TELL <GETP ,PRSO ,P?GDESC> " The tag says ">
           <PRINT-YEN .P>
           <TELL "." CR>
           <RTRUE>)
          (T <RFALSE>)>>

<OBJECT PYJAMAS
    (IN PLAYER)
    (DESC "pyjamas")
    (SYNONYM PYJAMAS PAJAMAS PJS)
    (ADJECTIVE BLUE)
    (FLAGS WEARBIT TAKEBIT PLURALBIT)
    (ACTION PYJAMAS-F)>

<ROUTINE PYJAMAS-F ("AUX" G)
    <COND (<VERB? EXAMINE>
           <TELL "Pale blue pyjamas with white piping, and Mika's, so the sleeves come over your hands." CR>)
          (<VERB? WEAR>
           <COND (<WORN? ,PYJAMAS> <TELL "You're already wearing them." CR>)
                 (<N==? ,HERE ,YOUR-ROOM> <TELL "Not here!" CR>)
                 (T
                  <DO (I 1 ,NGARMENTS)
                      <SET G <GET ,GARMENTS .I>>
                      <COND (<WORN? .G> <STASH .G>)>>
                  <MOVE ,PYJAMAS ,PLAYER>
                  <FSET ,PYJAMAS ,WORNBIT>
                  <TELL "You change back into your pyjamas." CR>)>)
          (<AND <VERB? UNWEAR DROP> <WORN? ,PYJAMAS>>
           <TELL "Put something else on instead." CR>)>>

<OBJECT TEE
    (IN DRESSER)
    (DESC "FRAG MASTER tee")
    (SYNONYM TEE T-SHIRT SHIRT TSHIRT)
    (ADJECTIVE FRAG MASTER OLD BLACK)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 1) (LOOK 1)
    (GDESC "Your old black FRAG MASTER tee, from the Starfall Online tournament. Only two hundred were ever made. It comes down to your knees now.")
    (ACTION GARMENT-F)>

<OBJECT HOODIE
    (IN DRESSER)
    (DESC "old hoodie")
    (SYNONYM HOODIE HOODY SWEATSHIRT)
    (ADJECTIVE OLD GREY GRAY)
    (FLAGS WEARBIT TAKEBIT VOWELBIT)
    (SLOT 1) (LOOK 1)
    (GDESC "Your old grey hoodie, soft with washing. You could fit in it twice now.")
    (ACTION GARMENT-F)>

<OBJECT JEANS
    (IN DRESSER)
    (DESC "old jeans")
    (SYNONYM JEANS TROUSERS)
    (ADJECTIVE OLD BAGGY BLUE)
    (FLAGS WEARBIT TAKEBIT PLURALBIT)
    (SLOT 2) (LOOK 1)
    (GDESC "Your old jeans. They only stay up with a belt cinched to the last hole, and the hems are rolled three times.")
    (ACTION GARMENT-F)>

<OBJECT BLOUSE
    (IN DRESSER)
    (DESC "white blouse")
    (SYNONYM BLOUSE TOP)
    (ADJECTIVE WHITE IRONED)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 1) (LOOK 3)
    (GDESC "One of Mika's, a crisp white blouse with tiny pearl buttons.")
    (ACTION GARMENT-F)>

<OBJECT PLEATED
    (IN DRESSER)
    (DESC "pleated skirt")
    (SYNONYM SKIRT)
    (ADJECTIVE PLEATED PINK SHORT)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 2) (LOOK 2)
    (GDESC "A short pink pleated skirt of Mika's. It swishes.")
    (ACTION GARMENT-F)>

<OBJECT LONG-SKIRT
    (IN DRESSER)
    (DESC "long skirt")
    (SYNONYM SKIRT)
    (ADJECTIVE LONG NAVY)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 2) (LOOK 3)
    (GDESC "A long navy skirt of Mika's, down to your ankles. Very proper. Very safe on a windy day.")
    (ACTION GARMENT-F)>

<OBJECT SUNDRESS
    (IN DRESSER)
    (DESC "sundress")
    (SYNONYM SUNDRESS DRESS)
    (ADJECTIVE SUN YELLOW FLORAL)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 3) (LOOK 2)
    (GDESC "A yellow sundress with little white flowers, which Mika says she's far too old for. She is twenty-three.")
    (ACTION GARMENT-F)>

<OBJECT LBD
    (IN DRESSER)
    (DESC "little black dress")
    (SYNONYM DRESS LBD)
    (ADJECTIVE LITTLE BLACK)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 3) (LOOK 3)
    (GDESC "Mika's little black dress. She lent it to you with the face of a woman lending a kidney.")
    (ACTION GARMENT-F)>

<OBJECT BRIEFS
    (IN DRESSER)
    (DESC "pair of white cotton briefs")
    (SYNONYM BRIEFS KNICKERS PANTIES UNDERWEAR)
    (ADJECTIVE WHITE COTTON PLAIN)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 4) (LOOK 0)
    (GDESC "Plain white cotton briefs. Sensible. Mika bought you a pack of five on the first morning and handed them over without making eye contact.")
    (ACTION GARMENT-F)>

<OBJECT BOW-BRIEFS
    (IN DRESSER)
    (DESC "pair of pink briefs with a bow")
    (SYNONYM BRIEFS KNICKERS PANTIES UNDERWEAR)
    (ADJECTIVE PINK BOW TINY)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 4) (LOOK 0)
    (GDESC "Pink briefs with a tiny bow at the front, for no reason anyone has ever explained to you.")
    (ACTION GARMENT-F)>

<OBJECT STRIPES
    (IN DRESSER)
    (DESC "pair of striped knickers")
    (SYNONYM KNICKERS PANTIES UNDERWEAR STRIPES)
    (ADJECTIVE STRIPED BLUE WHITE BLUE-AND-WHITE)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 4) (LOOK 0)
    (GDESC "Blue-and-white striped knickers, like a deckchair.")
    (ACTION GARMENT-F)>

<OBJECT BOYSHORTS
    (IN DRESSER)
    (DESC "pair of grey boyshorts")
    (SYNONYM BOYSHORTS SHORTS KNICKERS UNDERWEAR)
    (ADJECTIVE GREY GRAY BOY)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 4) (LOOK 0)
    (GDESC "Grey boyshorts. The nearest thing in the drawer to what you used to wear, and very comfy.")
    (ACTION GARMENT-F)>

<OBJECT SPORTS-BRA
    (IN DRESSER)
    (DESC "grey sports bra")
    (SYNONYM BRA)
    (ADJECTIVE GREY GRAY SPORTS)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 5) (LOOK 0)
    (GDESC "A grey sports bra: no hooks, pull it over your head. It fights back.")
    (ACTION GARMENT-F)>

<OBJECT WHITE-BRA
    (IN DRESSER)
    (DESC "plain white bra")
    (SYNONYM BRA)
    (ADJECTIVE PLAIN WHITE)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 5) (LOOK 0)
    (GDESC "A plain white bra with hooks at the back. Mika says everyone's first is a plain white one. She says it like a proverb.")
    (ACTION GARMENT-F)>

<OBJECT PINK-BRA
    (IN DRESSER)
    (DESC "pink bra with lace trim")
    (SYNONYM BRA)
    (ADJECTIVE PINK LACE)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 5) (LOOK 0)
    (GDESC "A pink bra with lace trim. It goes with the pink briefs, Mika says, as if that matters when nobody will see it. Apparently it does.")
    (ACTION GARMENT-F)>

<OBJECT LACE-BRA
    (IN PETAL)
    (DESC "black lace bra")
    (SYNONYM BRA)
    (ADJECTIVE BLACK LACE)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 5) (LOOK 0) (PRICE 28)
    (GDESC "A black lace bra from the spring line, which Ms. Kanzaki describes as a little bit dangerous.")
    (ACTION GARMENT-F)>

<OBJECT LACE-KNICKERS
    (IN PETAL)
    (DESC "pair of black lace knickers")
    (SYNONYM KNICKERS PANTIES UNDERWEAR)
    (ADJECTIVE BLACK LACE)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 4) (LOOK 0) (PRICE 22)
    (GDESC "Black lace knickers to match the bra. Nobody will ever see them. You'll know.")
    (ACTION GARMENT-F)>

<OBJECT SLIP-DRESS
    (IN PETAL)
    (DESC "red satin slip dress")
    (SYNONYM DRESS SLIP)
    (ADJECTIVE RED SATIN SLIP)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 3) (LOOK 3) (PRICE 88)
    (GDESC "A red satin slip dress that pours over the hanger like wine. It is the most expensive thing you have ever wanted.")
    (ACTION GARMENT-F)>

<OBJECT BUNNY-TEE
    (IN SECOND-CHANCE)
    (DESC "pink bunny tee")
    (SYNONYM TEE T-SHIRT SHIRT TSHIRT)
    (ADJECTIVE PINK BUNNY RABBIT)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 1) (LOOK 2) (PRICE 12)
    (GDESC "A pale pink tee with a bunny on it, holding a strawberry.")
    (ACTION GARMENT-F)>

<OBJECT GOWN
    (IN SECOND-CHANCE)
    (DESC "Moonveil gown")
    (SYNONYM GOWN DRESS COSTUME COSPLAY)
    (ADJECTIVE MOONVEIL SEREN PRINCESS SILVER)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 3) (LOOK 4) (PRICE 40)
    (GDESC "Princess Seren's Moonveil gown, from Starfall Online: silver and white, with a cape like a sheet of moonlight and stars embroidered on the hem. Somebody made it for a contest and never wore it. It's exactly your size.")
    (ACTION GARMENT-F)>

<OBJECT MOCHI-KNICKERS
    (IN SECOND-CHANCE)
    (DESC "pair of Mochi-Neko knickers")
    (SYNONYM KNICKERS PANTIES UNDERWEAR)
    (ADJECTIVE MOCHI NEKO MOCHI-NEKO KITTEN KITTY CAT PINK)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 4) (LOOK 0) (PRICE 16)
    (GDESC "Pink knickers with a Mochi-Neko kitten on the front: the round white one, with the little paws, looking up at you with enormous eyes. Still with the shop tag on. Goro has folded them very small and is not looking at you.")
    (ACTION GARMENT-F)>

<OBJECT MOCHI-BRA
    (IN SECOND-CHANCE)
    (DESC "Mochi-Neko bra")
    (SYNONYM BRA)
    (ADJECTIVE MOCHI NEKO MOCHI-NEKO KITTEN KITTY CAT PINK)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 5) (LOOK 0) (PRICE 24)
    (GDESC "A pink bra with a little Mochi-Neko kitten on each cup, to match the knickers. Two kittens, looking up at you with enormous eyes. Goro has put it in a paper bag before you've even decided.")
    (ACTION GARMENT-F)>

;"The heart set: three pieces"
<OBJECT HEART-TEE
    (IN SECOND-CHANCE)
    (DESC "cropped heart tee")
    (SYNONYM TEE T-SHIRT SHIRT TSHIRT TOP)
    (ADJECTIVE CROPPED CROP WHITE HEART RED)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 1) (LOOK 2) (PRICE 18)
    (GDESC "A cropped white T-shirt with a red heart on the front. It stops a good way above where your old T-shirts stopped.")
    (ACTION GARMENT-F)>

<OBJECT HEART-SKIRT
    (IN SECOND-CHANCE)
    (DESC "red heart skirt")
    (SYNONYM SKIRT)
    (ADJECTIVE RED SKATER HEART WHITE)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 2) (LOOK 2) (PRICE 26)
    (GDESC "A red skater skirt with a white heart on it. Short, and very twirly.")
    (ACTION GARMENT-F)>

<OBJECT HEART-EARRINGS
    (IN SECOND-CHANCE)
    (DESC "pair of heart earrings")
    (SYNONYM EARRINGS EARRING)
    (ADJECTIVE LITTLE RED HEART)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 8) (LOOK 0) (PRICE 10)
    (GDESC "Little red heart earrings, clip-on, which is just as well.")
    (ACTION GARMENT-F)>

<ROUTINE HEART-SET? ()
    <AND <WORN? ,HEART-TEE> <WORN? ,HEART-SKIRT> <WORN? ,HEART-EARRINGS>>>

<GLOBAL HEART-QUIP <>>

;"The bow set: four pieces, and Mika will notice"
<OBJECT BOW-BANDEAU
    (IN SECOND-CHANCE)
    (DESC "pink bandeau with a bow")
    (SYNONYM BANDEAU TOP)
    (ADJECTIVE PINK BOW LITTLE TUBE)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 1) (LOOK 2) (PRICE 18)
    (GDESC "A pink bandeau top with a little bow in the middle. It would be quite a lot of you, out in the world.")
    (ACTION GARMENT-F)>

<OBJECT BOW-SKIRT
    (IN SECOND-CHANCE)
    (DESC "pink skirt with a big bow")
    (SYNONYM SKIRT)
    (ADJECTIVE PINK FLARED BIG BOW)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 2) (LOOK 2) (PRICE 28)
    (GDESC "A short pink flared skirt with a big bow at the waist. It flares a LOT. It would twirl beautifully. It would also do whatever the wind told it to.")
    (ACTION GARMENT-F)>

<OBJECT HAIR-BOW
    (IN SECOND-CHANCE)
    (DESC "pink hair bow")
    (SYNONYM BOW RIBBON)
    (ADJECTIVE PINK SATIN HAIR)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 6) (LOOK 0) (PRICE 10)
    (GDESC "A big pink satin bow for your hair, on a clip.")
    (ACTION GARMENT-F)>

<OBJECT NECK-BOW
    (IN SECOND-CHANCE)
    (DESC "pink neck bow")
    (SYNONYM BOW RIBBON CHOKER)
    (ADJECTIVE PINK SATIN NECK)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 7) (LOOK 0) (PRICE 9)
    (GDESC "A pink satin ribbon to tie round your neck in a bow. Goro says it goes with the skirt and the bandeau and the hair bow, \"if you're going to do it, do it properly.\"")
    (ACTION GARMENT-F)>

<ROUTINE BOW-SET? ()
    <AND <WORN? ,BOW-BANDEAU> <WORN? ,BOW-SKIRT> <WORN? ,HAIR-BOW> <WORN? ,NECK-BOW>>>

<GLOBAL BOW-QUIP <>>

;"Mika, one quiet evening later in the week, at home"
<GLOBAL MIKA-TALKED <>>

<ROUTINE MIKA-QUIET ()
    <COND (<OR ,MIKA-TALKED <N==? ,HERE ,FLAT> <NOT <IN? ,MIKA ,HERE>>
               <L? ,DAY 4> <G? ,DAY 6> <L? ,PHASE ,PH-EVENING>>
           <RFALSE>)>
    <SETG MIKA-TALKED T>
    <CRLF>
    <TELL "Mika is sitting at the low table with two cups of tea and no magazines, which is how you know it's serious. She pushes one cup towards you." CR CR>
    <TELL "\"When Mum and Dad were working all the time,\" she says, \"I walked you to school. Six years. I did your lunches. I taught you to tie your shoes, and you never got it, you still do the bunny ears.\" She smiles into her tea. \"And I used to think, if I had a sister, we could do all the stuff. Clothes, and hair, and talking about boys on the stairs. I had it all planned. For twenty years.\"" CR CR>
    <TELL "She turns the cup round in her hands. \"I know I've been making a fuss. I suppose I always wanted a little sister. But I don't want you to think you have to be someone I imagined.\"" CR CR>
    <TELL "\"So.\" She looks at you properly, the way she hasn't all week, as if she's only just noticed you're there. \"What do YOU like? Not what I like on you. You.\"" CR CR>
    <TELL "You don't have a whole answer. You tell her some of it. She listens to all of it, and doesn't hold anything up against you to see if it fits, and when you've finished she says, \"Good. Keep finding out. I'll still be here,\" and then, because she can't help it, \"but the sundress really does suit you.\"" CR>
    <RTRUE>>

;"Mika, the first time she sees the whole bow set"
<ROUTINE MIKA-BOWS ()
    <COND (<AND <NOT ,BOW-QUIP> <IN? ,MIKA ,HERE> <BOW-SET?>>
           <SETG BOW-QUIP T>
           <CRLF>
           <TELL "Mika sees you and claps both hands over her mouth. \"Bows!\" she says. \"Bow in your hair, bow round your neck, bow on your skirt, bow on your... little sister, you're a PRESENT. Who are you for? Tell me. TELL me.\"" CR>
           <RTRUE>)
          (<AND <NOT ,HEART-QUIP> <IN? ,MIKA ,HERE> <HEART-SET?>>
           <SETG HEART-QUIP T>
           <CRLF>
           <TELL "\"Hearts!\" says Mika. \"Hearts on your shirt, hearts on your skirt, hearts in your EARS. You're a valentine. I'm taking a photo. Hold still.\"" CR>
           <RTRUE>)>
    <RFALSE>>

;"==========================================================================="
;" The wind: outdoors on a windy day, in a skirt"
;"==========================================================================="

<GLOBAL GUST-TURN 0>
<GLOBAL TURNS 0>

;"How much the wind can do with what you're wearing: 0 nothing, up to 4"
<ROUTINE SKIRT-RISK ("AUX" D B)
    <COND (<WORN? ,PYJAMAS> <RETURN 0>)>
    <SET D <WORN-IN-SLOT ,SL-DRESS>>
    <SET B <WORN-IN-SLOT ,SL-BOTTOM>>
    <COND (<==? .D ,GOWN> 1)
          (<EQUAL? .D ,SUNDRESS ,LBD> 2)
          (<==? .D ,SLIP-DRESS> 2)
          (<==? .B ,BOW-SKIRT> 4)
          (<==? .B ,HEART-SKIRT> 3)
          (<==? .B ,PLEATED> 3)
          (<==? .B ,LONG-SKIRT> 1)
          (T 0)>>

<ROUTINE GUST ("AUX" RISK K)
    <SET RISK <SKIRT-RISK>>
    <COND (<OR <0? .RISK> <NOT <WINDY?>> <NOT <OUTDOORS?>>
               <==? ,PHASE ,PH-NIGHT>
               <L? ,TURNS ,GUST-TURN>
               <G? <RANDOM 100> 12>>
           <RFALSE>)>
    <SETG GUST-TURN <+ ,TURNS 12>>
    <CRLF>
    ;"Saved: the longer the skirt, the likelier"
    <COND (<G? <RANDOM 5> .RISK>
           <COND (<1? .RISK>
                  <TELL "A gust comes down the street and tugs at your skirt, which is far too long and heavy to do anything but flap. You feel, briefly, very wise." CR>)
                 (<1? <RANDOM 2>>
                  <TELL "A gust comes down the street and grabs at your skirt. You clamp it down with both hands, just in time, like you've been doing it all your life." CR>)
                 (T
                  <TELL "The wind whips round the corner. Your hand's on your skirt before you've even thought about it. Nobody sees a thing." CR>)>
           <RTRUE>)>
    <COND (<1? <RANDOM 2>>
           <TELL "A gust comes down the street, gets under your skirt, and sends it straight up round your waist like a parachute. ">)
          (T
           <TELL "The wind whips round the corner and your skirt goes UP. All of it. You stand there for one long, very public second before you get it down. ">)>
    <SET K <WORN-IN-SLOT ,SL-KNICKERS>>
    <COND (<==? .K ,MOCHI-KNICKERS> <TELL "The whole street gets a good look at your Mochi-Neko kitten. It looks back.">)
          (<==? .K ,LACE-KNICKERS> <TELL "Black lace, in broad daylight. A delivery man drops a parcel.">)
          (<==? .K ,PERIOD-KNICKERS> <TELL "The big black period knickers. Of all the days. Of ALL the days.">)
          (<==? .K ,BOYSHORTS> <TELL "Grey boyshorts. Honestly, it could have been a lot worse.">)
          (<==? .K ,BOW-BRIEFS> <TELL "Pink, with a tiny bow. Someone behind you says \"aww\". That's somehow worse.">)
          (<==? .K ,STRIPES> <TELL "Blue-and-white stripes, like a flag. A very small flag. Flown in public.">)
          (.K <TELL "White cotton, for everyone. It could have been worse. You can't think how, just now.">)
          (T <TELL "And you aren't wearing any knickers. There is a very long silence on the street, and then a lady with a pram says, kindly, \"Oh, love.\"">)>
    <CRLF>
    <COND (<IN? ,MIKA ,HERE>
           <TELL "Mika steps in front of you like a bodyguard. \"Nothing to see! Move along!\"" CR>)
          (<IN? ,KENJI ,HERE>
           <TELL "Kenji turns the colour of a tomato and becomes extremely interested in a lamppost." CR>)
          (<IN? ,YUI ,HERE>
           <TELL "Yui squeaks and holds the back of your skirt down for you, which is sweet, and also too late." CR>)>
    <RTRUE>>

;"==========================================================================="
;" Home: your room"
;"==========================================================================="

<ROOM YOUR-ROOM
    (IN ROOMS)
    (DESC "Your Room")
    (FLAGS LIGHTBIT)
    (SOUTH TO FLAT)
    (OUT TO FLAT)
    (GLOBAL MIRROR)
    (ACTION YOUR-ROOM-F)>

<ROUTINE YOUR-ROOM-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Your room in Mika's flat: a futon-sized bed, a desk buried in energy-drink cans and a gaming laptop with a Starfall Online sticker">
           <COND (<IN? ,PINK-CAPSULE ,DESK>
                  <TELL " (and, next to the laptop, the empty pink capsule that started all this)">)>
           <TELL ", and, against the wall, a white dresser (">
           <COND (<FSET? ,DRESSER ,OPENBIT> <TELL "open">) (T <TELL "shut">)>
           <TELL ") with a long mirror beside it that Mika carried in on the first morning. The dresser used to hold three T-shirts. It doesn't any more. The door to the rest of the flat is south." CR>)>>

<OBJECT BED
    (IN YOUR-ROOM)
    (DESC "bed")
    (SYNONYM BED FUTON PILLOW)
    (FLAGS NDESCBIT SURFACEBIT CONTBIT OPENBIT)
    (CAPACITY 50)
    (ACTION BED-F)>

<ROUTINE BED-F ()
    <COND (<VERB? EXAMINE>
           <TELL "Your bed, with the duvet in the shape of somebody who got out of it in a hurry." CR>)
          (<VERB? ENTER CLIMB>
           <V-SLEEP>)>>

<OBJECT DRESSER
    (IN YOUR-ROOM)
    (DESC "dresser")
    (SYNONYM DRESSER DRAWER DRAWERS WARDROBE)
    (ADJECTIVE WHITE)
    (FLAGS NDESCBIT CONTBIT OPENABLEBIT SEARCHBIT)
    (CAPACITY 200)
    (ACTION DRESSER-F)>

<ROUTINE DRESSER-F ()
    <COND (<AND <VERB? EXAMINE SEARCH> <NOT <FSET? ,DRESSER ,OPENBIT>>>
           <TELL "A white dresser, three drawers high, which now holds half of Mika's wardrobe and all of yours, which isn't much. It's shut." CR>)
          (<VERB? EXAMINE SEARCH>
           <TELL "Half of Mika's wardrobe and all of yours, which isn't much. In it: ">
           <COND (<FIRST? ,DRESSER> <PRINT-CONTENTS ,DRESSER>)
                 (T <TELL "nothing at all">)>
           <TELL ". (You can WEAR anything here.)" CR>)
          (<AND <VERB? OPEN> <NOT <FSET? ,DRESSER ,OPENBIT>>>
           <FSET ,DRESSER ,OPENBIT>
           <TELL "You pull the drawers open. Knickers and bras in the top one, folded by Mika into tiny origami squares; tops and skirts below; dresses in the bottom drawer, which jams. In it: ">
           <PRINT-CONTENTS ,DRESSER>
           <TELL "." CR>)
          (<AND <VERB? PUT-IN> <==? ,PRSI ,DRESSER> <==? ,PRSO ,BLUE-CAPSULE> ,MIDNIGHT>
           <CHOOSE-GIRL>)>>

<ROUTINE PRINT-CONTENTS (C "AUX" O N)
    <SET O <FIRST? .C>>
    <REPEAT ()
        <COND (<NOT .O> <RETURN>)>
        <SET N <NEXT? .O>>
        <TELL A .O>
        <COND (<AND .N <NOT <NEXT? .N>>> <TELL " and ">)
              (.N <TELL ", ">)>
        <SET O .N>>>

<OBJECT MIRROR
    (IN LOCAL-GLOBALS)
    (DESC "mirror")
    (SYNONYM MIRROR REFLECTION GIRL)
    (ADJECTIVE LONG)
    (FLAGS NDESCBIT)
    (ACTION MIRROR-F)>

<ROUTINE MIRROR-F ()
    <COND (<AND <VERB? EXAMINE SEARCH> <MIRROR-SCENE?>>
           <MIRROR-SCENE>)
          (<VERB? EXAMINE SEARCH>
           <DESCRIBE-ME>)>>

<ROUTINE DESCRIBE-ME ()
    <TELL "A girl of about nineteen, smallish, with ">
    <PRINT <GET ,HAIRS ,HAIR>>
    <TELL " hair to her shoulders and your eyes, exactly your eyes, looking back out of a face you're still getting used to. Kana, Mika calls you: it was the nearest name to Kenta she could think of at seven in the morning." CR>
    <TELL "You're wearing: ">
    <COND (<WORN? ,PYJAMAS> <TELL "pyjamas.">)
          (<OUTER-DRESSED?> <DESCRIBE-LOOK>)
          (T <TELL "not enough to go out in.">)>
    <COND (<AND <NOT <WORN? ,PYJAMAS>> <OR <WORN-IN-SLOT ,SL-KNICKERS> <WORN-IN-SLOT ,SL-BRA>>>
           <TELL " Underneath, where only you know: ">
           <COND (<WORN-IN-SLOT ,SL-KNICKERS> <TELL A <WORN-IN-SLOT ,SL-KNICKERS>>)
                 (T <TELL "no knickers">)>
           <TELL " and ">
           <COND (<WORN-IN-SLOT ,SL-BRA> <TELL A <WORN-IN-SLOT ,SL-BRA>>)
                 (T <TELL "no bra">)>
           <TELL ".">)>
    <COND (<WORN-IN-SLOT ,SL-HAIR> <TELL " In your hair: " A <WORN-IN-SLOT ,SL-HAIR> ".">)>
    <COND (<WORN-IN-SLOT ,SL-NECK> <TELL " Round your neck: " A <WORN-IN-SLOT ,SL-NECK> ".">)>
    <COND (<WORN-IN-SLOT ,SL-EARS> <TELL " In your ears: " A <WORN-IN-SLOT ,SL-EARS> ".">)>
    <COND (,SOAKED <TELL " You're also soaked to the skin.">)>
    <CRLF>>

<OBJECT ME-OBJ
    (IN GLOBAL-OBJECTS)
    (DESC "yourself")
    (SYNONYM KANA)
    (FLAGS NARTICLEBIT NDESCBIT)
    (ACTION ME-OBJ-F)>

<ROUTINE ME-OBJ-F ()
    <COND (<VERB? EXAMINE> <DESCRIBE-ME>)>>

<OBJECT DESK
    (IN YOUR-ROOM)
    (DESC "desk")
    (SYNONYM DESK LAPTOP CANS COMPUTER)
    (ADJECTIVE GAMING)
    (FLAGS NDESCBIT SURFACEBIT CONTBIT OPENBIT)
    (CAPACITY 20)
    (ACTION DESK-F)>

<ROUTINE DESK-F ()
    <COND (<VERB? EXAMINE>
           <TELL "Your laptop, open on the Starfall Online login screen. Your character, a tank called Ironbark, is level 80. In the last week you've logged in once, and the girl's voice that said \"pulling now\" over voice chat made Kenji go quiet for a full minute.">
           <COND (<IN? ,PINK-CAPSULE ,DESK> <TELL " Next to the laptop sits the empty pink capsule.">)>
           <COND (<NOT ,READ-INBOX> <TELL " In the corner of the screen, a little envelope is blinking: unread mail.">)>
           <COND (<IN? ,ESSAY ,DESK> <TELL " Under the cans are some printed pages: your Rome essay, half done.">)>
           <COND (<IN? ,POEMS ,DESK> <TELL " And there's a slim book of poems that isn't yours.">)>
           <CRLF>)
          (<VERB? TURN-ON>
           <TELL "Not now. Kenji would want to raid, and you'd have to talk." CR>)>>

<OBJECT PINK-CAPSULE
    (IN DESK)
    (DESC "pink capsule")
    (SYNONYM CAPSULE SHELL)
    (ADJECTIVE PINK EMPTY PLASTIC)
    (FLAGS TAKEBIT)
    (ACTION PINK-CAPSULE-F)>

<ROUTINE PINK-CAPSULE-F ()
    <COND (<VERB? EXAMINE>
           <TELL "The empty pink capsule that did this. It says MIRACLE GACHA on it, with a drawing of a winking tanuki. It still smells faintly of cherries. Someone clever might know what was in it." CR>)
          (<VERB? EAT> <TELL "It's empty. And look what happened last time." CR>)
          (<VERB? OPEN> <TELL "It pops open: empty, except for a faint smell of cherries." CR>)>>

;"Kenta's unfinished life: things he left lying about"

<GLOBAL READ-INBOX <>>
<GLOBAL ESSAY-DONE <>>
<GLOBAL ESSAY-HANDED <>>
<GLOBAL POEMS-RETURNED <>>

<OBJECT INBOX
    (IN YOUR-ROOM)
    (DESC "unread mail")
    (SYNONYM MAIL EMAIL EMAILS INBOX MESSAGE MESSAGES ENVELOPE)
    (ADJECTIVE UNREAD LITTLE)
    (FLAGS NDESCBIT NARTICLEBIT READBIT)
    (ACTION INBOX-F)>

<ROUTINE INBOX-F ()
    <COND (<VERB? READ EXAMINE OPEN>
           <SETG READ-INBOX T>
           <TELL "Two messages for Kenta." CR CR>
           <TELL "One is from Dr. Ishida: \"Kenta, your Rome essay has not arrived, and neither have you. I have given you until Friday, because you are the only student who laughs at the allotment jokes. Get well. Finish the sentence. I.\"">
           <COND (<IN? ,ESSAY ,DESK> <TELL " (The essay is on the desk. You could FINISH it.)">)>
           <CRLF> <CRLF>
           <TELL "The other is a whisper from Starfall Online, forwarded to your email because you haven't logged in. It's from Kenji's healer, Mossleaf: \"ironbark where are you. guild keeps asking, i said flu. i ran the swamp dungeon with a pug tank and we wiped six times. he doesnt even taunt. come back whenever ok. i'll keep healing whoever shows up.\"" CR>
           <RTRUE>)>>

<OBJECT ESSAY
    (IN DESK)
    (DESC "Rome essay")
    (SYNONYM ESSAY ASSIGNMENT PAGES PAPER)
    (ADJECTIVE ROME HISTORY UNFINISHED PRINTED HALF)
    (FLAGS TAKEBIT READBIT)
    (ACTION ESSAY-F)>

<ROUTINE ESSAY-F ()
    <COND (<VERB? READ EXAMINE>
           <COND (,ESSAY-DONE
                  <TELL "\"The Decline of Rome: Causes and Consequences,\" by Kenta, for Dr. Ishida. Three thousand words, finished, in two different moods. The name at the top is still Kenta's." CR>)
                 (T
                  <TELL "\"The Decline of Rome: Causes and Consequences,\" by Kenta, for Dr. Ishida. Twelve hundred words of three thousand, and it stops in the middle of a sentence: \"The Empire did not fall so much as\". You read it twice. You have no idea how that sentence was going to end." CR>)>)>>

<SYNTAX FINISH OBJECT = V-WRITE>
<SYNTAX WRITE OBJECT = V-WRITE>
<VERB-SYNONYM WRITE TYPE>

<ROUTINE V-WRITE ()
    <COND (<N==? ,PRSO ,ESSAY> <TELL "That doesn't need finishing." CR>)
          (,ESSAY-DONE <TELL "It's finished. You'd only make it worse." CR>)
          (<N==? ,HERE ,YOUR-ROOM> <TELL "You'll need the laptop on your desk at home." CR>)
          (<L? ,PHASE ,PH-EVENING> <TELL "Not now. That's an evening job, with the door shut." CR>)
          (T
           <SETG ESSAY-DONE T>
           <MOVE ,ESSAY ,PLAYER>
           <TELL "You clear the cans off the desk and sit down with Kenta's essay. His notes make sense to you, which is a relief, and then don't, which is stranger: you can remember writing them, but not what you were thinking." CR CR>
           <TELL "Your tea has gone cold by the time you get to the end, and the sentence that stopped is the last thing you fix. \"The Empire did not fall so much as change, slowly and then all at once, into something its founders would not have recognised, which went on calling itself Rome anyway.\"" CR CR>
           <TELL "You print it. The name at the top is still Kenta's. You leave it there. (Dr. Ishida takes essays at his morning lecture.)" CR>)>>

<OBJECT POEMS
    (IN DESK)
    (DESC "book of poems")
    (SYNONYM BOOK POEMS POETRY NOTE)
    (ADJECTIVE SLIM POETRY YUI'S LIBRARY)
    (FLAGS TAKEBIT READBIT)
    (ACTION POEMS-F)>

<ROUTINE POEMS-F ()
    <COND (<VERB? READ EXAMINE OPEN>
           <TELL "A slim library book of poems. In February Yui pushed it across the desk to the boy who lent her pens and said, \"You'll like the third one,\" which was the only whole sentence she ever said to him. The third poem is about a heron standing in a flooded rice field in the rain, waiting for nothing in particular. Folded inside is a note in Yui's round handwriting: \"Did you like the third one? Y.\" You never answered it. You did like it. You read it again now, and find that you still do, though not, perhaps, in quite the same way." CR>)>>

;"Giving the poems back to Yui"
<ROUTINE RETURN-POEMS ()
    <REMOVE ,POEMS>
    <COND (<NOT ,POEMS-RETURNED>
           <SETG POEMS-RETURNED T>
           <SETG YUI-LOVE <+ ,YUI-LOVE 1>>)>
    <COND (,YUI-TOLD
           <TELL "Yui takes the book and holds it against her chest. \"You kept it,\" she says. \"Did you like the third one?\" You tell her yes: then, and now. She looks at you for a long moment, as if she's checking something against her notes. \"So that's the same,\" she says quietly. \"I wondered what would be.\" Then: \"Is it the same because you're still him? Or because you'd like it anyway?\" Neither of you knows. She seems to like that better than an answer." CR>)
          (T
           <TELL "\"My poems!\" Yui turns the book over. \"I lent this to Kenta. Did he give it to you?\" You say he asked you to bring it back, and that he said he liked the third one. Yui goes very pink. \"He never said,\" she says. \"He never said anything at all.\" She puts the note in her pocket without reading it, as if she already knows what it says." CR>)>>

;"A quiet night with the mirror, once, in the middle of the week"
<GLOBAL MIRROR-SEEN <>>

<ROUTINE MIRROR-SCENE? ()
    <AND <NOT ,MIRROR-SEEN> <==? ,HERE ,YOUR-ROOM> <==? ,PHASE ,PH-NIGHT>
         <G=? ,DAY 3> <L=? ,DAY 6>>>

<ROUTINE MIRROR-SCENE ("AUX" L)
    <SETG MIRROR-SEEN T>
    <SET L <OUTFIT-LOOK>>
    <TELL "The flat is quiet. Mika's television mutters through the wall, and then stops. You turn off the big light and leave the desk lamp on, and the girl in the long mirror does the same." CR CR>
    <TELL "You stand there for a while. Nobody needs anything from you. Nobody is watching." CR CR>
    <COND (<==? .L ,LK-BOYISH>
           <TELL "You're in Kenta's old clothes, and you try to remember what Kenta's voice sounded like: not the words, just the sound of it, coming out of you. You can almost do it. Almost.">)
          (<EQUAL? .L ,LK-CUTE ,LK-ELEGANT ,LK-COSPLAY>
           <TELL "You look at what you're wearing and wonder whether you'd still have chosen it if nobody were ever going to see. You turn to one side, and then the other, and find you don't know, and that you'd quite like to.">)
          (<OR ,READ-INBOX <NOT <IN? ,POEMS ,DESK>>>
           <TELL "You think about the heron in Yui's poem, and about Ironbark, standing in the swamp dungeon taking hits for everyone. Kenta liked both of those things. You wonder whether Kana likes them too, or whether she's only remembering that she used to.">)
          (T
           <TELL "You open your mouth to say something to her, and for a moment you can't remember what it was going to be.">)>
    <CRLF> <CRLF>
    <TELL "Then the moment passes, the way they do. The girl in the mirror yawns when you do." CR>>

;"==========================================================================="
;" Home: Mika's flat"
;"==========================================================================="

<ROOM FLAT
    (IN ROOMS)
    (DESC "Mika's Flat")
    (FLAGS LIGHTBIT)
    (NORTH TO YOUR-ROOM)
    (WEST TO BATHROOM)
    (EAST TO MIKA-ROOM)
    (SOUTH PER LEAVE-FLAT)
    (OUT PER LEAVE-FLAT)
    (ACTION FLAT-F)>

<ROUTINE FLAT-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The main room of Mika's flat: a kitchenette, a low table with two cushions, a fridge covered in magnets, and a clothes rail of Mika's that has been slowly migrating towards your room all week. Your room is north, Mika's is east, and the bathroom is west. The front door is south." CR>)
          (<AND <==? .RARG ,M-ENTER> <IN? ,MIKA ,FLAT>>
           <MIKA-GREETS>)>>

<ROUTINE LEAVE-FLAT ()
    <COND (<WORN? ,PYJAMAS>
           <TELL "Mika plants herself in the doorway. \"You are NOT going out in your pyjamas. Dresser. Now.\"" CR>
           <RFALSE>)
          (<NOT <WORN-IN-SLOT ,SL-KNICKERS>>
           <COND (<IN? ,MIKA ,FLAT>
                  <TELL "Mika folds her arms in the doorway and looks at you the way she looks at a bad hem. \"Knickers,\" she says. \"Going commando is not an option for a girl, little sister. Not in Sakuragaoka, not in April, and not in MY clothes.\"" CR>)
                 (T <TELL "At the door you stop. You can hear Mika as clearly as if she were here: going commando is not an option for a girl, little sister. Knickers first." CR>)>
           <RFALSE>)
          (<NOT <WORN-IN-SLOT ,SL-BRA>>
           <COND (<IN? ,MIKA ,FLAT>
                  <TELL "\"Bra,\" says Mika, without even looking up from her phone. \"I can tell from here. Everyone on the number six bus will be able to tell from there. Hooks at the back. I'll show you, if you ask nicely.\"" CR>)
                 (T <TELL "At the door you stop, and look down, and go back for a bra. Mika would never let you hear the end of it." CR>)>
           <RFALSE>)
          (<NOT <OUTER-DRESSED?>>
           <TELL "You're not dressed. Not properly. Mika, from the kitchen: \"Top AND bottom, little sister. Or a dress.\"" CR>
           <RFALSE>)>
    <COND (<AND <RAINY?> <NOT <IN? ,UMBRELLA ,PLAYER>> <IN? ,MIKA ,FLAT>>
           <TELL "\"You'll drown,\" Mika calls after you. \"SunnyMart has umbrellas!\"" CR CR>)>
    <COND (<==? ,PHASE ,PH-MORNING>
           <SETG PHASE ,PH-DAY>
           <SETG PHASE-TURNS 0>
           <PLACE-PEOPLE>)>
    ,HEIGHTS>

<OBJECT FRIDGE
    (IN FLAT)
    (DESC "fridge")
    (SYNONYM FRIDGE MAGNETS REFRIGERATOR)
    (FLAGS NDESCBIT)
    (ACTION FRIDGE-F)>

<ROUTINE FRIDGE-F ()
    <COND (<VERB? EXAMINE OPEN SEARCH>
           <TELL "Milk, eggs, a lot of kimchi, and a shelf labelled MIKA'S PUDDING in marker pen. It's empty. Mika's pudding never lasts. A magnet on the door says I'D RATHER BE SHOPPING." CR>)>>

<OBJECT MIKA
    (IN FLAT)
    (DESC "Mika")
    (SYNONYM MIKA SISTER)
    (ADJECTIVE BIG MY)
    (FLAGS PERSONBIT FEMALEBIT NARTICLEBIT)
    (ACTION MIKA-F)>

<ROUTINE MIKA-GREETS ("AUX" L)
    <COND (<==? ,MIKA-DAY ,DAY> <RFALSE>)>
    <SETG MIKA-DAY ,DAY>
    <CRLF>
    <COND (<NOT ,MIKA-COVER>
           <SETG MIKA-COVER T>
           <TELL "Mika is at the table with toast and a plan. \"Right,\" she says. \"Cover story. You're Kana, my cousin from Sendai, staying a while. Kenta has gone home to the countryside with a terrible flu. Nobody will ever check. Nobody ever checks.\" She points her toast at you. \"And if anyone asks where your cousin Kenta went, cough.\"" CR>
           <RTRUE>)>
    <SET L <OUTFIT-LOOK>>
    <COND (<==? .L ,LK-PYJAMAS>
           <TELL "\"Morning, little sister,\" Mika sings, from somewhere inside the fridge.">)
          (<==? .L ,LK-CUTE>
           <TELL "Mika puts down her coffee and clasps her hands. \"Look at you. LOOK at you. I have waited twenty-three years for this.\"">)
          (<==? .L ,LK-BOYISH>
           <TELL "Mika looks at your old clothes and makes a small, wounded noise. \"I gave you a whole dresser,\" she says. \"A whole one.\"">)
          (<==? .L ,LK-ELEGANT>
           <TELL "Mika looks you up and down. \"Who are we impressing?\" she asks, delighted.">)
          (<==? .L ,LK-COSPLAY>
           <TELL "Mika stares. \"Is that... for Kenji?\" she says. \"Oh, little sister. Oh, no. Oh, YES.\"">)
          (T
           <TELL "Mika tilts her head at your outfit, opens her mouth, and closes it again. \"Brave,\" she says.">)>
    <CRLF>>

<GLOBAL YUKATA-SHOWN <>>

<ROUTINE MIKA-F ()
    <COND (<==? ,WINNER ,MIKA> <ORDER ,MIKA>)
          (<VERB? EXAMINE>
           <TELL "Your big sister Mika: twenty-three, works at Petal Boutique, fashionable to the point of danger. She has always, always wanted a little sister, and is enjoying this far more than is decent." CR>)
          (<AND <VERB? TALK-TO> <NOT ,YUKATA-SHOWN> <EQUAL? ,DAY 5 6>>
           <SETG YUKATA-SHOWN T>
           <TELL "Mika holds up a new yukata against herself: navy blue, with little white rabbits leaping across it. \"For Sunday! I bought it on my lunch break. Do you want to coordinate? I've got a pink one with the same rabbits that would fit you. Matching sisters.\" She pauses. \"Or not matching. Your choice. But matching.\"" CR>)
          (<VERB? TALK-TO>
           <COND (<==? ,DAY 7> <TELL "\"Sakura Night!\" says Mika. \"Lanterns on the river at nine. Have you asked anyone? Ask someone, little sister.\"" CR>)
                 (<==? ,CURE 0> <TELL "\"You still have that capsule thing?\" says Mika. \"Show it to someone clever. Professor Kuroda, in chemistry. He's terrifying, but he's clever.\"" CR>)
                 (<NOT ,HIRED> <TELL "\"If you need money,\" says Mika, \"Mr. Tanaka at SunnyMart hires anyone who can smile. Practise smiling.\"" CR>)
                 (T <TELL "Mika tells you about a customer who tried on forty-one scarves and bought none. It takes a while." CR>)>)
          (<VERB? KISS> <TELL "Mika kisses you on the top of the head instead, and ruffles your hair." CR>)
          (<VERB? CONFESS> <TELL "\"I love you too, little sister,\" says Mika, not understanding at all." CR>)
          (<VERB? GIVE>
           <COND (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <TELL "Mika gasps. \"Pudding? For ME?\" She eats it standing up at the fridge, with her eyes closed. \"Best little sister,\" she says. \"Best. Ever.\"" CR>)
                 (<==? ,PRSO ,BLUE-CAPSULE>
                  <TELL "Mika looks at the blue capsule for a long time, and closes your fingers over it. \"Your choice,\" she says. \"Not mine. But I'd miss her.\"" CR>)
                 (T <TELL "\"Keep it,\" says Mika." CR>)>)
          (<AND <VERB? ASK-ABOUT TELL-ABOUT> <==? ,PRSO ,MIKA>>
           <COND (<EQUAL? ,PRSI ,PERIOD-TOPIC ,PAD-PACKET ,PILL-STRIP> <PERIOD-TALK ,MIKA>)
                 (<==? ,PRSI ,TRUTH> <TELL "\"I already know, silly,\" says Mika. \"I was there. I screamed.\"" CR>)
                 (<AND <==? ,PRSI ,TANUKI-TOPIC> <G=? ,CURE 3>>
                  <TELL "\"A little raccoon dog in a big hat who sells sweets in the rain and leaves you notes?\" Mika clasps her hands. \"That's ADORABLE. Can we keep him? I'd knit him a scarf.\"" CR>)
                 (<==? ,PRSI ,TANUKI-TOPIC> <TELL "\"Tanuki? Old Mrs. Sato at Kusuri-ya knows every story in Sakuragaoka,\" says Mika. \"Ask her.\"" CR>)
                 (<==? ,PRSI ,CAPSULE-TOPIC ,PINK-CAPSULE> <TELL "\"Show it to Professor Kuroda,\" says Mika. \"Chemistry lab, on campus. He's terrifying, but he's clever.\"" CR>)
                 (<==? ,PRSI ,BLUE-CAPSULE> <TELL "\"Your choice,\" says Mika quietly. \"Not mine.\"" CR>)
                 (<==? ,PRSI ,JOB-TOPIC> <TELL "\"Mr. Tanaka at SunnyMart hires anyone who can smile,\" says Mika. \"Five till nine.\"" CR>)
                 (<EQUAL? ,PRSI ,FESTIVAL ,NIGHT-TOPIC> <TELL "\"Sakura Night!\" Mika sighs. \"Lanterns on the river, everyone in yukata, someone confessing under every tree. Ask someone, little sister. Life is short.\"" CR>)
                 (<==? ,PRSI ,KENJI> <TELL "\"Kenji?\" Mika smirks. \"He's been to the door four times this week asking after Kenta. He brought soup. He's sweet on someone, that one.\"" CR>)
                 (<==? ,PRSI ,YUI> <TELL "\"The literature girl you've liked for a year?\" Mika grins. \"Wear something cute.\"" CR>)
                 (<==? ,PRSI ,RAIN-TOPIC> <TELL "\"Take an umbrella,\" says Mika, who never does." CR>)
                 (<==? ,PRSI ,FEELINGS> <TELL "\"Tell THEM, not me,\" says Mika. \"Under the lanterns. That's what they're for.\"" CR>)
                 (T <TELL "\"No idea,\" says Mika cheerfully." CR>)>)>>

;"==========================================================================="
;" Sakura Heights, and Tanuki Alley"
;"==========================================================================="

<ROUTINE SKY ()
    <SKY-WEATHER>
    <FESTIVAL-PREP>>

;"The town getting ready for Sakura Night, a little more each day"
<ROUTINE FESTIVAL-PREP ()
    <COND (<G=? ,DAY 7> <RTRUE>)
          (<EQUAL? ,HERE ,MAIN-STREET ,LOWER-STREET>
           <COND (<L=? ,DAY 2> <TELL " A man on a ladder is stringing paper lanterns along the arcade, a few at a time.">)
                 (<L=? ,DAY 4> <TELL " Pink paper lanterns hang all along the arcade now, unlit, swaying, and every shop window has a SAKURA NIGHT poster.">)
                 (T <TELL " The lanterns along the arcade are up and tested, and the shops are selling yukata, fans and little paper boats for the river. Everyone you pass is talking about Sunday.">)>)
          (<==? ,HERE ,PARK>
           <COND (<L=? ,DAY 2> <TELL " A council van is parked under the trees, unloading coils of wire.">)
                 (<L=? ,DAY 4> <TELL " Men on ladders are hanging lantern wire between the cherry trees along the river.">)
                 (T <TELL " Stalls are going up along the riverbank: takoyaki, candied apples, goldfish scooping, and a shooting gallery with a tanuki plushie as first prize. Someone is testing a loudspeaker. \"Hello. Hello. Sakura Night. Hello.\"">)>)
          (<==? ,HERE ,STATION-ROAD>
           <COND (<G=? ,DAY 5> <TELL " There's a banner across the road now: SAKURA NIGHT, SUNDAY, LANTERNS AT NINE.">)>)
          (<==? ,HERE ,HEIGHTS>
           <COND (<G=? ,DAY 4> <TELL " Someone has hung a tiny paper lantern round the stone tanuki's neck.">)>)>>

<ROUTINE SKY-WEATHER ()
    <COND (<RAINY?>
           <COND (<==? ,PHASE ,PH-NIGHT> <TELL " Rain pours through the streetlights, and the gutters run like rivers.">)
                 (T <TELL " Rain is falling, steady and grey, and the petals are plastered to the pavement.">)>)
          (<AND <WINDY?> <N==? ,PHASE ,PH-NIGHT>>
           <TELL " The wind is up, shaking the cherry trees, and petals are going past sideways. A day to keep one hand on your skirt.">)
          (<==? ,PHASE ,PH-NIGHT> <TELL " It's night, and the streetlights make pink clouds of the cherry trees.">)
          (<==? ,PHASE ,PH-EVENING> <TELL " The evening sky is pink and lilac, and the lamps are coming on.">)
          (T <TELL " Cherry blossom drifts down over everything, like slow pink snow.">)>>

<ROOM HEIGHTS
    (IN ROOMS)
    (DESC "Sakura Heights")
    (FLAGS LIGHTBIT)
    (NORTH TO FLAT)
    (IN TO FLAT)
    (EAST TO ALLEY)
    (WEST TO CAMPUS)
    (SOUTH TO MAIN-STREET)
    (ACTION HEIGHTS-F)>

<ROUTINE HEIGHTS-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The street outside Sakura Heights, the block where Mika's flat is (north). The university gates are west, and the shopping street runs south. To the east, between two old brick walls, is the narrow mouth of an alley. By the corner stands a little stone tanuki statue.">
           <SKY>
           <CRLF>)>>

<OBJECT STATUE
    (IN HEIGHTS)
    (DESC "stone tanuki")
    (SYNONYM STATUE TANUKI BASE)
    (ADJECTIVE STONE LITTLE TANUKI)
    (FLAGS NDESCBIT READBIT)
    (ACTION STATUE-F)>

<ROUTINE STATUE-F ()
    <COND (<VERB? EXAMINE READ>
           <TELL "The little stone tanuki by Sakura Heights, with his big hat and his bigger belly, and a sake bottle, and someone's offering of a rice cracker. You'd swear he winked." CR>
           <COND (<AND <==? ,CURE 2>>
                  <TELL CR "On the base, half worn away: \"ON RAINY NIGHTS, IN THE ALLEY, I DO BUSINESS.\"" CR>
                  <LEARN-LEGEND>)
                 (<G=? ,CURE 3>
                  <TELL CR "On the base, half worn away: \"ON RAINY NIGHTS, IN THE ALLEY, I DO BUSINESS.\"" CR>)>
           <RTRUE>)
          (<VERB? GIVE PUT-ON>
           <COND (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <TELL "You leave the pudding at the tanuki's feet, with the rice cracker. It seems only polite." CR>)
                 (T <TELL "The tanuki doesn't want that." CR>)>)
          (<VERB? RUB> <TELL "His belly is worn smooth by a hundred years of people rubbing it for luck. You add your share." CR>)>>

<ROOM ALLEY
    (IN ROOMS)
    (DESC "Tanuki Alley")
    (FLAGS LIGHTBIT)
    (WEST TO HEIGHTS)
    (OUT TO HEIGHTS)
    (ACTION ALLEY-F)>

<ROUTINE ALLEY-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A narrow alley between two old brick walls, behind Sakura Heights. It goes nowhere: crates, a drainpipe, moss. The street is back west.">
           <COND (<IN? ,GACHA ,ALLEY>
                  <TELL " And at the end of it, where nothing stood a moment ago, a pink capsule machine glows and hums in the rain.">)
                 (T
                  <TELL " At the end there's a dry, clean rectangle on the cobbles, the size of a vending machine, where the rain never seems to fall.">)>
           <CRLF>)>>

<OBJECT GACHA
    (DESC "capsule machine")
    (SYNONYM MACHINE GACHA SLOT HANDLE)
    (ADJECTIVE PINK CAPSULE MIRACLE GACHA)
    (FLAGS NDESCBIT)
    (ACTION GACHA-F)>

<ROUTINE GACHA-F ()
    <COND (<VERB? EXAMINE READ>
           <TELL "The machine: pink, glowing, humming in the rain. MIRACLE GACHA, and a winking tanuki. There are two buttons: A NEW YOU (100 yen) and RETURN (10,000 yen)">
           <COND (<G=? ,CURE 4> <TELL ", which has gone dark and says SOLD OUT">)>
           <TELL ". There's a slot that shouldn't take notes, and a handle." CR>)
          (<VERB? PUSH PULL TURN-IT>
           <TELL "Pick a button first: A NEW YOU, or RETURN." CR>)
          (<VERB? BUY> <TELL "Which? PRESS NEW YOU, or PRESS RETURN." CR>)
          (<VERB? ATTACK> <TELL "You kick it. From somewhere, a chuckle: \"Hm hm hm.\"" CR>)>>

<OBJECT NEWYOU-BUTTON
    (DESC "A NEW YOU button")
    (SYNONYM BUTTON YOU)
    (ADJECTIVE NEW PINK)
    (FLAGS NDESCBIT)
    (ACTION NEWYOU-BUTTON-F)>

<ROUTINE NEWYOU-BUTTON-F ()
    <COND (<VERB? PUSH BUY TURN-IT>
           <COND (<L? ,YEN 1> <TELL "You don't have a hundred yen." CR>)
                 (T
                  <SETG YEN <- ,YEN 1>>
                  <SETG HAIR <+ <MOD ,HAIR 6> 1>>
                  <TELL "You turn the handle. A pink capsule; a pink sweet; you eat it, because apparently you never learn. Your scalp tingles. In the puddle at your feet, your hair is ">
                  <PRINT <GET ,HAIRS ,HAIR>>
                  <TELL " now. From somewhere, a chuckle: \"Hm hm hm.\"" CR>)>)
          (<VERB? EXAMINE> <TELL "A NEW YOU: 100 yen." CR>)>>

<OBJECT RETURN-BUTTON
    (DESC "RETURN button")
    (SYNONYM RETURN BUTTON)
    (ADJECTIVE RETURN BLUE)
    (FLAGS NDESCBIT)
    (ACTION RETURN-BUTTON-F)>

<ROUTINE RETURN-BUTTON-F ()
    <COND (<VERB? PUSH BUY TURN-IT>
           <COND (<G=? ,CURE 4> <TELL "The RETURN button is dark. SOLD OUT, it says. One each." CR>)
                 (<L? ,YEN 100>
                  <TELL "RETURN costs ten thousand yen. You have ">
                  <PRINT-YEN ,YEN>
                  <TELL ". You'll need to WORK for it." CR>)
                 (T <BUY-RETURN>)>)
          (<VERB? EXAMINE> <TELL "RETURN: 10,000 yen." CR>)>>

<ROUTINE BUY-RETURN ()
    <SETG YEN <- ,YEN 100>>
    <SETG CURE 4>
    <MOVE ,BLUE-CAPSULE ,PLAYER>
    <MOVE ,PON ,ALLEY>
    <SETG SCORE <+ ,SCORE 10>>
    <TELL "You feed ten thousand yen into a slot that shouldn't take notes, and turn the handle. CLUNK. A blue capsule, cold as a marble." CR CR>
    <TELL "\"Hm hm hm.\" A very small old man in a very large hat is sitting on a crate beside the machine, where nobody was sitting a moment ago. He has a striped tail. He doesn't seem to know, or care." CR CR>
    <TELL "\"That one only works under the full moon,\" he says. \"Midnight on the twenty-sixth. Not before. Not after. Swallow it then and you're who you were. Don't, and you're who you are.\" He smiles with a great many teeth. \"Either's a good you. I don't sell bad ones.\"" CR>>

<OBJECT BLUE-CAPSULE
    (DESC "blue capsule")
    (SYNONYM CAPSULE SWEET MARBLE)
    (ADJECTIVE BLUE COLD)
    (FLAGS TAKEBIT EDIBLEBIT)
    (ACTION BLUE-CAPSULE-F)>

<ROUTINE BLUE-CAPSULE-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A blue capsule, cold as a marble, with a blue sweet inside.">
           <COND (,MIDNIGHT <TELL " It's glowing.">)>
           <TELL " The tanuki said: midnight on the twenty-sixth, under the full moon." CR>)
          (<VERB? EAT>
           <COND (,MIDNIGHT <CHOOSE-BOY>)
                 (T <TELL "\"Not before,\" the old man said. \"Not after.\" Midnight on the twenty-sixth. You put it back in your pocket." CR>)>)
          (<AND <VERB? DROP PUT-IN> ,MIDNIGHT>
           <CHOOSE-GIRL>)>>

<OBJECT PON
    (DESC "old man in a large hat")
    (SYNONYM MAN PON TANUKI HAT)
    (ADJECTIVE OLD SMALL VERY LARGE)
    (FLAGS PERSONBIT VOWELBIT)
    (ACTION PON-F)>

<ROUTINE PON-F ()
    <COND (<==? ,WINNER ,PON> <ORDER ,PON>)
          (<VERB? EXAMINE>
           <TELL "A very small old man in a very large hat, sitting on a crate. He has a striped tail, and a leaf tucked in his hatband." CR>)
          (<VERB? TALK-TO ASK-ABOUT TELL-ABOUT HELLO>
           <TELL "Old Pon tips his enormous hat. \"Midnight on the twenty-sixth,\" he says. \"Under the full moon. Hm hm. You'll know.\" He looks at you sidelong. \"Mind, nobody ever comes back for it. They always come and LOOK, though.\"" CR>)
          (<VERB? GIVE>
           <COND (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <TELL "The pudding vanishes so fast you never see it go. \"Hm hm hm,\" says the old man, very pleased, licking a paw that is very nearly a hand." CR>)
                 (T <TELL "\"No refunds,\" says the old man." CR>)>)>>

;"==========================================================================="
;" The university"
;"==========================================================================="

<ROOM CAMPUS
    (IN ROOMS)
    (DESC "Sakuragaoka University")
    (FLAGS LIGHTBIT)
    (EAST TO HEIGHTS)
    (OUT TO HEIGHTS)
    (NORTH PER TO-LECTURES)
    (WEST PER TO-LAB)
    (SOUTH TO TOILETS)
    (ACTION CAMPUS-F)>

<ROUTINE CAMPUS-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The main corridor of the old arts building, all scuffed lino and noticeboards. The lecture hall is north, the chemistry lab west, and the gates back to the street east. A short side corridor leads south, to the toilets and the cafeteria." CR>)>>

<ROUTINE TO-LECTURES ()
    <COND (<LECTURE-ON?> ,LECTURE-HALL)
          (<AND <==? ,PHASE ,PH-DAY> <L=? ,DAY 5> <L? <CLOCK-MINUTES> 780>>
           <TELL "The lecture hall is locked for lunch. The afternoon lecture starts at one." CR> <RFALSE>)
          (T <TELL "The lecture hall is locked. No lectures now." CR> <RFALSE>)>>

;"Lunch, between the two lectures"
<ROUTINE LUNCHTIME? ("AUX" M)
    <COND (<OR <G? ,DAY 5> <N==? ,PHASE ,PH-DAY>> <RFALSE>)>
    <SET M <CLOCK-MINUTES>>
    <AND <G=? .M 720> <L? .M 780>>>

;"The cafeteria is open in the daytime on weekdays"
<ROUTINE CAFETERIA-OPEN? ()
    <AND <L=? ,DAY 5> <==? ,PHASE ,PH-DAY>>>

<ROOM CAFETERIA
    (IN ROOMS)
    (DESC "Cafeteria")
    (FLAGS LIGHTBIT)
    (NORTH TO TOILETS)
    (OUT TO TOILETS)
    (ACTION CAFETERIA-F)>

<ROUTINE CAFETERIA-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The university cafeteria: long tables, plastic chairs, a wall of windows steamed up from the inside, and a counter with a laminated menu and a tired-looking rice cooker the size of a dustbin. ">
           <COND (<LUNCHTIME?>
                  <TELL "It's packed. Half the university is here, shouting over curry.">)
                 (<CAFETERIA-OPEN?>
                  <TELL "A few students are spread out over the tables with laptops and cold tea. The lunch lady is doing a crossword.">)
                 (T
                  <TELL "The shutter is down over the counter, and the chairs are up on the tables.">)>
           <TELL " The corridor back to the toilets is north." CR>)>>

<OBJECT CURRY
    (IN CAFETERIA)
    (DESC "katsu curry")
    (SYNONYM CURRY KATSU LUNCH MENU)
    (ADJECTIVE KATSU LUNCH CHICKEN)
    (FLAGS NDESCBIT NARTICLEBIT)
    (ACTION CURRY-F)>

<ROUTINE CURRY-F ()
    <COND (<VERB? EXAMINE>
           <TELL "The laminated menu has one thing on it that anybody ever orders: katsu curry, five hundred yen." CR>)
          (<VERB? BUY EAT TAKE>
           <COND (<NOT <CAFETERIA-OPEN?>> <TELL "The shutter is down. No curry now." CR>)
                 (<L? ,YEN 5> <TELL "You count your coins. Not enough for curry." CR>)
                 (T
                  <SETG YEN <- ,YEN 5>>
                  <TELL "Five hundred yen buys you a plate of katsu curry, which you eat at the end of a long table">
                  <COND (<AND <IN? ,KENJI ,HERE> <IN? ,YUI ,HERE>>
                         <TELL " with Kenji and Yui. Kenji steals one piece of your katsu, as is traditional, and Yui gives you one of hers, as is also traditional">)
                        (<IN? ,KENJI ,HERE> <TELL " with Kenji, who steals one piece of your katsu, as is traditional">)
                        (<IN? ,YUI ,HERE> <TELL " with Yui, who tells you about her lecture notes in some detail">)>
                  <TELL ". It's exactly as good as it always is." CR>)>)>>

;"Lectures, Monday to Friday: 9 am to noon, and 1 pm to 4 pm"
<ROUTINE LECTURE-ON? ("AUX" M)
    <COND (<OR <G? ,DAY 5> <N==? ,PHASE ,PH-DAY>> <RFALSE>)>
    <SET M <CLOCK-MINUTES>>
    <OR <L? .M 720> <AND <G=? .M 780> <L? .M 960>>>>

<ROUTINE AFTERNOON-LECTURE? ()
    <COND (<G=? <CLOCK-MINUTES> 780> 1) (T 0)>>

<GLOBAL LECTURE-WAS-ON <>>

;"Called every turn: starts and ends lectures, and sends everyone out at the end"
<ROUTINE CHECK-LECTURES ("AUX" (ON <LECTURE-ON?>))
    <COND (<==? .ON ,LECTURE-WAS-ON> <RFALSE>)>
    <SETG LECTURE-WAS-ON .ON>
    <PLACE-PEOPLE>
    <COND (<AND .ON <==? ,HERE ,CAFETERIA> <1? <AFTERNOON-LECTURE?>>>
           <CRLF>
           <TELL "A bell rings out in the corridor. All over the cafeteria, people groan and stack their trays. Kenji and Yui head back towards the lecture hall. \"Calculus,\" says Yui, the way other people say \"dentist\"." CR>
           <RTRUE>)
          (<AND <NOT .ON> <==? ,HERE ,CAFETERIA> <LUNCHTIME?>>
           <CRLF>
           <TELL "The doors bang open and the lunch rush pours in, Kenji and Yui somewhere in the middle of it. They wave and grab a table. (You could BUY CURRY.)" CR>
           <RTRUE>)
          (<AND .ON <==? ,HERE ,CAMPUS>>
           <CRLF>
           <TELL "A bell rings somewhere, and students start drifting into the lecture hall to the north." CR>
           <RTRUE>)
          (<AND <NOT .ON> <==? ,HERE ,LECTURE-HALL>>
           <CRLF>
           <COND (<AND <==? ,PHASE ,PH-DAY> <L? <CLOCK-MINUTES> 780>>
                  <TELL "At twelve on the dot, Dr. Ishida breaks off mid-sentence and says, \"Lunch.\" The hall empties in about four seconds, and you go with it. Most of it is heading for the cafeteria." CR CR>)
                 (T
                  <TELL "At four exactly, Professor Hayashi caps her pen, says \"Derivatives next time. Read chapter three,\" and is gone before anyone can ask her anything. That's lectures over for the day." CR CR>)>
           <GOTO ,CAMPUS>
           <RTRUE>)>
    <RFALSE>>

<ROUTINE TO-LAB ()
    <COND (<AND <==? ,PHASE ,PH-DAY> <L=? ,DAY 5>> ,CHEM-LAB)
          (T <TELL "The chemistry lab is locked. A note on the door in neat capitals: BACK MONDAY TO FRIDAY. DO NOT TOUCH ANYTHING. - K." CR> <RFALSE>)>>

<ROOM TOILETS
    (IN ROOMS)
    (DESC "By the Toilets")
    (FLAGS LIGHTBIT)
    (NORTH TO CAMPUS)
    (OUT TO CAMPUS)
    (EAST TO LADIES)
    (WEST PER INTO-GENTS)
    (SOUTH TO CAFETERIA)
    (ACTION TOILETS-F)>

<ROUTINE TOILETS-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A short side corridor smelling of floor polish, with two doors you used to walk past without thinking: the GENTS to the west, with a little blue man on it, and the LADIES to the east, with a little red woman. The main corridor is back north, and the side corridor carries on south to the cafeteria." CR>)>>

<ROUTINE INTO-GENTS ()
    <GENTS-SCENE>
    <RFALSE>>

<ROUTINE GENTS-SCENE ()
    <COND (<NOT ,GENTS-ONCE>
           <SETG GENTS-ONCE T>
           <TELL "Out of nineteen years of habit, you push the door with the little blue man and walk straight in." CR CR>
           <TELL "A second-year at the urinal looks over his shoulder at you. You look at him. Somebody's tap drips. \"Um,\" he says." CR CR>
           <TELL "You walk out backwards, very slowly, and let the door close. By lunch, everyone in the arts building has heard about it." CR>)
          (T <TELL "Not again. Not ever again. (The ladies' is east.)" CR>)>>

<OBJECT GENTS
    (IN TOILETS)
    (DESC "gents'")
    (SYNONYM GENTS MENS TOILET LOO)
    (ADJECTIVE MENS GENTS)
    (FLAGS NDESCBIT NARTICLEBIT)
    (ACTION GENTS-F)>

<ROUTINE GENTS-F ()
    <COND (<VERB? EXAMINE> <TELL "A door with a little blue man on it." CR>)
          (<VERB? ENTER OPEN> <GENTS-SCENE>)>>

<ROOM LADIES
    (IN ROOMS)
    (DESC "Ladies'")
    (FLAGS LIGHTBIT)
    (OUT TO TOILETS)
    (WEST TO TOILETS)
    (GLOBAL MIRROR TOILET)
    (ACTION LADIES-F)>

<ROUTINE LADIES-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Pink tiles, a long mirror, and a queue. Nobody looks at you twice. The corridor is back out west." CR>)
          (<==? .RARG ,M-ENTER>
           <COND (<NOT ,LADIES-ONCE>
                  <SETG LADIES-ONCE T>
                  <SETG SCORE <+ ,SCORE 5>>
                  <TELL "You stand in front of the door with the little red woman on it for a long moment, and then you go in." CR CR>
                  <TELL "There's a queue. There is always a queue, you will learn. In the mirror, three girls are fixing their hair and discussing a boy called Daichi. One of them lends you a hair clip without being asked. Nobody screams. Nobody even notices. Somehow that's the strangest part." CR CR>)>)>>

<OBJECT LADIES-DOOR
    (IN TOILETS)
    (DESC "ladies'")
    (SYNONYM LADIES WOMENS TOILET LOO)
    (ADJECTIVE LADIES WOMENS)
    (FLAGS NDESCBIT NARTICLEBIT)
    (ACTION LADIES-DOOR-F)>

<ROUTINE LADIES-DOOR-F ()
    <COND (<VERB? EXAMINE> <TELL "A door with a little red woman on it." CR>)
          (<VERB? ENTER OPEN> <GOTO ,LADIES>)>>

<ROOM LECTURE-HALL
    (IN ROOMS)
    (DESC "Lecture Hall")
    (FLAGS LIGHTBIT)
    (SOUTH TO CAMPUS)
    (OUT TO CAMPUS)
    (ACTION LECTURE-HALL-F)>

<ROUTINE LECTURE-HALL-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A raked lecture hall smelling of radiators and old coffee. ">
           <COND (<1? <AFTERNOON-LECTURE?>>
                  <TELL "Down at the front, Professor Hayashi, small and precise in a grey cardigan, is filling the third whiteboard of the afternoon with calculus and wiping the first one clean to make room for more.">)
                 (T
                  <TELL "Down at the front, Dr. Ishida, who lectures in everything else, is explaining something with great enthusiasm and no slides.">)>
           <TELL " Your usual seat is in the fourth row. The corridor is south." CR>)>>

<OBJECT SEAT
    (IN LECTURE-HALL)
    (DESC "your seat")
    (SYNONYM SEAT CHAIR PLACE ROW)
    (ADJECTIVE MY USUAL FOURTH)
    (FLAGS NDESCBIT NARTICLEBIT)
    (ACTION SEAT-F)>

<ROUTINE SEAT-F ()
    <COND (<VERB? EXAMINE> <TELL "Your usual seat in the fourth row, with FRAG scratched into the desk. You did that in first term." CR>)
          (<VERB? TAKE ENTER CLIMB> <SIT-IN-SEAT>)>>

<ROOM CHEM-LAB
    (IN ROOMS)
    (DESC "Chemistry Lab")
    (FLAGS LIGHTBIT)
    (EAST TO CAMPUS)
    (OUT TO CAMPUS)
    (ACTION CHEM-LAB-F)>

<ROUTINE CHEM-LAB-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Black benches, fume cupboards, a spectrometer that hums like a fridge, and a sign: DO NOT TOUCH ANYTHING. - K. The corridor is east." CR>)>>

;"==========================================================================="
;" Kenji"
;"==========================================================================="

<OBJECT KENJI
    (DESC "Kenji")
    (SYNONYM KENJI OTA FRIEND)
    (ADJECTIVE KENJI BEST)
    (FLAGS PERSONBIT NARTICLEBIT)
    (ACTION KENJI-F)>

<ROUTINE KENJI-F ()
    <COND (<==? ,WINNER ,KENJI> <ORDER ,KENJI>)
          (<VERB? EXAMINE>
           <TELL "Kenji Ota, your best friend since middle school: hair that has never met a comb, a Starfall Online guild hoodie, and the slightly haunted look of a healer whose tank hasn't logged in for a week.">
           <COND (,KENJI-TOLD <TELL " He knows now, and keeps sneaking looks at you, as if checking you're still there.">)
                 (T <TELL " He doesn't know it's you.">)>
           <CRLF>)
          (<VERB? TALK-TO> <KENJI-TALK>)
          (<VERB? CONFESS> <CONFESS ,KENJI>)
          (<VERB? KISS>
           <COND (<AND <==? ,ANSWERER ,KENJI> <==? ,ANSWER 3>>
                  <TELL "Kenji goes red to the tips of his ears, and kisses you back, very carefully, as if you might break." CR>)
                 (T <TELL "Kenji would die on the spot. Better not." CR>)>)
          (<AND <VERB? GIVE> <==? ,PRSO ,PLUSH>>
           <REMOVE ,PLUSH>
           <COND (<NOT ,KENJI-PLUSH>
                  <SETG KENJI-PLUSH T>
                  <SETG KENJI-LOVE <+ ,KENJI-LOVE 2>>)>
           <TELL "Kenji stares at the tanuki plushie. \"You got it. You GOT it. The crane game owed me eleven thousand yen and you got it.\" He hugs it, and then, after a moment of visible courage, hugs you, very briefly, and goes red to the ears." CR>)
          (<VERB? GIVE>
           <COND (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <SETG KENJI-LOVE <+ ,KENJI-LOVE 1>>
                  <TELL "Kenji eats the pudding in two bites. \"Kenta used to buy me these,\" he says, and looks at you strangely." CR>)
                 (<==? ,PRSO ,BLUE-CAPSULE>
                  <TELL "\"Huh,\" says Kenji. \"Looks like a healing potion.\" He gives it back. \"Don't waste it.\"" CR>)
                 (T <TELL "Kenji looks at it, puzzled, and hands it back." CR>)>)
          (<AND <VERB? TELL-ABOUT ASK-ABOUT> <==? ,PRSO ,KENJI>> <KENJI-TOPIC>)>>

<ROUTINE KENJI-TALK ("AUX" L)
    <COND (<AND ,KENJI-TOLD <NOT ,KENJI-AFTER> <G? ,DAY ,KENJI-TOLD-DAY>>
           <SETG KENJI-DAY ,DAY>
           <KENJI-AFTERWARDS>
           <RTRUE>)>
    <COND (<NOT ,KENJI-MET>
           <SETG KENJI-MET T>
           <SETG KENJI-DAY ,DAY>
           <SETG KENJI-LOVE <+ ,KENJI-LOVE 1>>
           <TELL "Kenji looks up. \"Oh! Hi. That's my friend's seat, normally,\" he says, and then, \"no, sit, he's not here. He's got flu. He's not answering his phone. Six days.\" He pushes his hair out of his eyes. \"I'm Kenji.\"" CR CR>
           <TELL "You tell him you're Kana, Kenta's cousin. Kenji's eyes go round. \"Kenta has a COUSIN? He never tells me anything. He's got the attention span of a goldfish in a raid.\"" CR>
           <RTRUE>)>
    <COND (<N==? ,KENJI-DAY ,DAY>
           <SETG KENJI-DAY ,DAY>
           <SETG KENJI-LOVE <+ ,KENJI-LOVE 1>>
           <SET L <OUTFIT-LOOK>>
           <COND (<AND ,SOAKED <NOT ,KENJI-LENT> <G=? ,KENJI-LOVE 3>>
                  <SETG KENJI-LENT T>
                  <SETG KENJI-LOVE <+ ,KENJI-LOVE 2>>
                  <TELL "Kenji takes one look at you, dripping, and pulls off his guild hoodie and drops it over your head without a word. It smells of him and of instant ramen. \"Give it back whenever,\" he mumbles, to his shoes." CR>
                  <RTRUE>)
                 (<==? .L ,LK-COSPLAY>
                  <COND (<NOT ,KENJI-GOWN>
                         <SETG KENJI-GOWN T>
                         <SETG KENJI-LOVE <+ ,KENJI-LOVE 3>>
                         <TELL "Kenji turns round and drops his pen. And his phone. And, very nearly, himself." CR CR>
                         <TELL "\"That's,\" he says. \"That's the Moonveil gown. That's PRINCESS SEREN. Do you know what that is? Do you know who that is? She's the best healer in the... she's...\" He stops. He has gone a colour you've never seen on him. \"You look,\" he says, and can't finish, and doesn't need to." CR>)
                        (T <TELL "\"Seren again,\" Kenji breathes, and has to sit down." CR>)>
                  <RTRUE>)
                 (<AND <WORN? ,TEE> <NOT ,KENJI-FRAG>>
                  <SETG KENJI-FRAG T>
                  <TELL "Kenji stares at your shirt. \"That's a FRAG MASTER tee,\" he says slowly. \"They only made two hundred. Kenta has one. Kenta never lets ANYONE...\" He looks up at your face, and frowns, the way he frowns at a boss fight he can't work out." CR>
                  <RTRUE>)
                 (<==? .L ,LK-CUTE> <TELL "Kenji looks at you and then very hard at the ceiling. \"You look nice,\" he tells the ceiling.">)
                 (<==? .L ,LK-ELEGANT> <TELL "\"Whoa,\" says Kenji. \"Are you going somewhere? You look like you're going somewhere.\"">)
                 (T <TELL "\"Hey, Kana,\" says Kenji, and makes room for you.">)>
           <TELL " ">)>
    <SETG KENJI-CHAT <+ ,KENJI-CHAT 1>>
    <SET L <MOD ,KENJI-CHAT 4>>
    <COND (<==? .L 1> <TELL "He tells you about Thursday's raid. Without a tank, they wiped eleven times. \"Kenta would've held aggro,\" he says, gloomily." CR>)
          (<==? .L 2> <TELL "He shows you a crane-game plushie on his phone: a fat tanuki with a leaf on its head. \"I'm getting it this week,\" he says. \"I have a system.\"" CR>)
          (<==? .L 3> <TELL "He asks if you play Starfall. You say a little. He shows you his healer. You know every piece of his gear, and where he got it, and you very carefully say nothing." CR>)
          (T <TELL "He talks about nothing for a while, the way you two always did. It's nice. It's almost like normal." CR>)>>

<ROUTINE KENJI-TOPIC ()
    <COND (<EQUAL? ,PRSI ,PERIOD-TOPIC ,PAD-PACKET ,PILL-STRIP> <PERIOD-TALK ,KENJI>)
          (<==? ,PRSI ,TRUTH> <TELL-TRUTH ,KENJI>)
          (<EQUAL? ,PRSI ,FEELINGS> <CONFESS ,KENJI>)
          (<EQUAL? ,PRSI ,FESTIVAL ,NIGHT-TOPIC> <ASK-OUT ,KENJI>)
          (<EQUAL? ,PRSI ,PLUSH>
           <TELL "\"The crane game owes me eleven thousand yen,\" says Kenji darkly. \"That tanuki is MINE.\"" CR>)
          (<==? ,PRSI ,GAME-TOPIC>
           <TELL "\"Raid Night is Thursdays,\" says Kenji. \"Or it was. Our tank's gone. You don't... tank, do you?\" He looks at you hopefully." CR>)
          (<==? ,PRSI ,KENTA-TOPIC>
           <COND (,KENJI-TOLD <TELL "\"You're right here,\" says Kenji, and grins, and then looks away." CR>)
                 (T <TELL "\"I took him soup,\" says Kenji. \"Mika wouldn't let me in. She said he was contagious. She was wearing his hoodie.\"" CR>)>)
          (<==? ,PRSI ,YUI>
           <TELL "\"Yui? She's nice. Kenta's liked her for a year,\" says Kenji, and then, \"don't tell him I told you. Or her. Or anyone.\"" CR>)
          (<EQUAL? ,PRSI ,CAPSULE-TOPIC ,TANUKI-TOPIC ,PINK-CAPSULE>
           <TELL "\"MIRACLE GACHA?\" says Kenji. \"Never heard of it. Sounds like a scam. Sounds like a FUN scam.\"" CR>)
          (<==? ,PRSI ,GOWN>
           <TELL "\"The Moonveil gown,\" says Kenji, reverently. \"Princess Seren's. If I ever saw someone in that I think I'd actually die.\"" CR>)
          (T <TELL "Kenji thinks about it. \"No idea,\" he says." CR>)>>

;"==========================================================================="
;" Yui"
;"==========================================================================="

<OBJECT YUI
    (DESC "Yui")
    (SYNONYM YUI HOSHINO GIRL)
    (ADJECTIVE YUI)
    (FLAGS PERSONBIT FEMALEBIT NARTICLEBIT)
    (ACTION YUI-F)>

<ROUTINE YUI-F ()
    <COND (<==? ,WINNER ,YUI> <ORDER ,YUI>)
          (<VERB? EXAMINE>
           <TELL "Yui Hoshino, from literature: round glasses, a cardigan with a book in every pocket, and a pencil case with a kitten on it. You've liked her for a year. You lent her pens for most of it. She never knew your name." CR>)
          (<VERB? TALK-TO> <YUI-TALK>)
          (<VERB? CONFESS> <CONFESS ,YUI>)
          (<VERB? KISS>
           <COND (<AND <==? ,ANSWERER ,YUI> <==? ,ANSWER 3>>
                  <TELL "Yui closes her eyes and kisses you, and her glasses bump your nose, and you both laugh." CR>)
                 (T <TELL "Yui would drop every book she's carrying. Better not." CR>)>)
          (<VERB? GIVE>
           <COND (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <COND (<NOT ,YUI-PUDDING>
                         <SETG YUI-PUDDING T>
                         <SETG YUI-LOVE <+ ,YUI-LOVE 2>>)>
                  <TELL "Yui's eyes light up. \"Custard pudding? How did you know?\" She eats it in tiny careful spoonfuls, to make it last, and tells you about the library cat, who is called Professor, and who sleeps on the poetry." CR>)
                 (<==? ,PRSO ,POEMS> <RETURN-POEMS>)
                 (T <TELL "Yui smiles and shakes her head." CR>)>)
          (<AND <VERB? TELL-ABOUT ASK-ABOUT> <==? ,PRSO ,YUI>> <YUI-TOPIC>)>>

<ROUTINE YUI-TALK ("AUX" L)
    <COND (<AND ,YUI-TOLD <NOT ,YUI-AFTER> <G? ,DAY ,YUI-TOLD-DAY>>
           <SETG YUI-DAY ,DAY>
           <YUI-AFTERWARDS>
           <RTRUE>)>
    <COND (<NOT ,YUI-MET>
           <SETG YUI-MET T>
           <SETG YUI-DAY ,DAY>
           <SETG YUI-LOVE <+ ,YUI-LOVE 1>>
           <TELL "Yui looks up from her book. \"Oh, hello. Are you new? I'm Yui.\" She pushes her glasses up. \"Do you know the boy who usually sits there? Kenta? He's been away. He always lent me pens.\" She looks at the empty seat. \"I never asked his name. I had to find it out from Kenji. Isn't that awful?\"" CR>
           <RTRUE>)>
    <COND (<N==? ,YUI-DAY ,DAY>
           <SETG YUI-DAY ,DAY>
           <SETG YUI-LOVE <+ ,YUI-LOVE 1>>
           <SET L <OUTFIT-LOOK>>
           <COND (<AND ,SOAKED <NOT ,YUI-LENT> <G=? ,YUI-LOVE 3>>
                  <SETG YUI-LENT T>
                  <SETG YUI-LOVE <+ ,YUI-LOVE 2>>
                  <TELL "\"Oh, you're SOAKED,\" says Yui, and takes off her cardigan, books and all, and puts it round your shoulders. It's warm, and smells of paper and vanilla. \"Give it back tomorrow,\" she says. \"Or whenever.\"" CR>
                  <RTRUE>)
                 (<==? .L ,LK-CUTE>
                  <SETG YUI-LOVE <+ ,YUI-LOVE 1>>
                  <TELL "Yui's whole face lights up. \"Oh, I love that,\" she says. \"You look like the heroine in the book I'm reading. The one everyone likes.\"">)
                 (<==? .L ,LK-ELEGANT> <TELL "\"You look so grown-up,\" says Yui, a little shyly.">)
                 (<==? .L ,LK-COSPLAY> <TELL "Yui blinks at the gown. \"Is that from Kenji's game?\" she whispers. \"It's beautiful. Is it a dare?\"">)
                 (<==? .L ,LK-BOYISH> <TELL "\"Comfy,\" says Yui, kindly, looking at your old hoodie-and-jeans.">)
                 (T <TELL "\"Hello again,\" says Yui.">)>
           <TELL " ">)>
    <SETG YUI-CHAT <+ ,YUI-CHAT 1>>
    <SET L <MOD ,YUI-CHAT 4>>
    <COND (<==? .L 1> <TELL "She tells you about the novel she's reading, in which everyone is in love with the wrong person, beautifully." CR>)
          (<==? .L 2> <TELL "She shows you a photo of Professor, the library cat, asleep on the poetry shelf. \"He only sleeps on poetry,\" she says. \"He has taste.\"" CR>)
          (<==? .L 3> <TELL "She lends you a pen. It's one of yours. Kenta's. She doesn't know. You keep it." CR>)
          (T <TELL "You talk about books, and pudding, and nothing at all, and the hour goes very fast." CR>)>>

<ROUTINE YUI-TOPIC ()
    <COND (<EQUAL? ,PRSI ,PERIOD-TOPIC ,PAD-PACKET ,PILL-STRIP> <PERIOD-TALK ,YUI>)
          (<==? ,PRSI ,TRUTH> <TELL-TRUTH ,YUI>)
          (<==? ,PRSI ,FEELINGS> <CONFESS ,YUI>)
          (<EQUAL? ,PRSI ,FESTIVAL ,NIGHT-TOPIC> <ASK-OUT ,YUI>)
          (<==? ,PRSI ,KENTA-TOPIC>
           <COND (,YUI-TOLD <TELL "Yui smiles at you. \"The boy who lent me pens,\" she says softly." CR>)
                 (T <TELL "\"I hope he's better soon,\" says Yui. \"I miss his pens.\" She goes pink. \"I mean. The pens.\"" CR>)>)
          (<==? ,PRSI ,KENJI> <TELL "\"Kenji's sweet,\" says Yui. \"He's been so sad without Kenta. He keeps saving him a seat.\"" CR>)
          (<EQUAL? ,PRSI ,TANUKI-TOPIC>
           <TELL "\"Tanuki are tricksters in the old stories,\" says Yui. \"They change shape with a leaf on their heads. They always keep their bargains, though. Every story says so.\"" CR>)
          (<==? ,PRSI ,RAIN-TOPIC> <TELL "\"I like the rain,\" says Yui. \"Everyone reads more.\"" CR>)
          (T <TELL "Yui thinks about it seriously, and then admits she doesn't know." CR>)>>

;"==========================================================================="
;" Hearts: the truth, Sakura Night, and the lanterns"
;"==========================================================================="

<ROUTINE TELL-TRUTH (WHO "AUX" LOVE)
    <SET LOVE <COND (<==? .WHO ,KENJI> ,KENJI-LOVE) (T ,YUI-LOVE)>>
    <COND (<OR <AND <==? .WHO ,KENJI> ,KENJI-TOLD> <AND <==? .WHO ,YUI> ,YUI-TOLD>>
           <TELL D .WHO " already knows." CR>
           <RTRUE>)
          (<L? .LOVE 3>
           <TELL "You open your mouth to tell " D .WHO " everything, and lose your nerve. You don't know each other well enough yet. Not this version of you." CR>
           <RTRUE>)>
    <COND (<NOT ,TRUTH-ONCE>
           <SETG TRUTH-ONCE T>
           <SETG SCORE <+ ,SCORE 5>>)>
    <TELL "You tell " D .WHO " everything: the rain, the machine, the pink sweet, who you were. It all comes out in a rush." CR CR>
    <COND (<==? .WHO ,KENJI>
           <SETG KENJI-TOLD T>
           <SETG KENJI-TOLD-DAY ,DAY>
           <SETG KENJI-LOVE <+ ,KENJI-LOVE 3>>
           <TELL "Kenji laughs. Then he stops laughing, because you've told him about the raid in second year when he healed for six hours with a fever and made you swear never to tell anyone. Nobody else knows about that. Nobody." CR CR>
           <TELL "\"Kenta?\" he says. \"KENTA?\" He sits down on the floor, right there. \"That's why you hold aggro like that,\" he says faintly. \"Nobody holds aggro like that.\" And then, much worse: \"Wait. I told you you looked NICE.\"" CR>)
          (T
           <SETG YUI-TOLD T>
           <SETG YUI-TOLD-DAY ,DAY>
           <SETG YUI-LOVE <+ ,YUI-LOVE 3>>
           <TELL "Yui doesn't laugh. She listens to every word, with her book shut on her finger, the way she listens to a story she's decided to believe." CR CR>
           <TELL "\"You're Kenta,\" she says at last. \"The boy who lent me pens.\" She looks at you for a long time. \"I'm glad I know your name properly now. Both of them.\"" CR>)>>

;"The day after you tell them, each of them comes back to it, in their own way.
  Kenji has to square the friend he lost with the one in front of him; Yui wants
  to know what carried over."
<GLOBAL KENJI-TOLD-DAY 0>
<GLOBAL YUI-TOLD-DAY 0>
<GLOBAL KENJI-AFTER <>>
<GLOBAL YUI-AFTER <>>
<GLOBAL ASKED-BY <>>
<GLOBAL YOUR-ANSWER 0>

<ROUTINE KENJI-AFTERWARDS ()
    <SETG KENJI-AFTER T>
    <SETG ASKED-BY ,KENJI>
    <TELL "Kenji has clearly been rehearsing jokes all night. \"So do I call you Kenta, or Kana, or Ironbark,\" he says, \"or do I just shout TAUNT and see who turns round.\" He does three more. They get worse. Then he runs out, and sits looking at his hands." CR CR>
    <TELL "\"I miss him,\" he says. \"Is that weird? You're right here. But I miss Thursday nights, and you on voice going 'pulling now' in that stupid flat voice, and me going 'I've got you.' I keep thinking, if I just log in, he'll be there.\" He looks at you sideways. \"Can I ask you something? You don't have to answer.\"" CR CR>
    <TELL "\"When the moon thing happens. Are you hoping to go back? Or are you just afraid you're supposed to?\"" CR CR>
    <TELL "(You could say HOPING, or AFRAID, or UNSURE.)" CR>>

<ROUTINE YUI-AFTERWARDS ()
    <SETG YUI-AFTER T>
    <SETG ASKED-BY ,YUI>
    <TELL "Yui has brought a list. Of course she has: a page torn out of her notebook, in three colours." CR CR>
    <TELL "\"I'm sorry,\" she says. \"I just want to understand. Do you remember the poem I lent you? The heron one?\" You do. \"Do you still like it?\" You do. She ticks something off. \"And you still don't like coriander. And you still hold your pen like that.\" Tick, tick. Then she stops, and looks at the next question for a long time." CR CR>
    <TELL "\"Is there anything you like now that you didn't before? Something that's just yours?\" She doesn't wait for an answer. \"I don't mind which one's the real one,\" she says. \"I don't think books have a real edition. I just want to know who I'm talking to, so I can keep talking to them.\"" CR CR>
    <TELL "She folds up the list. \"One more. When the moon comes. Are you hoping to go back, or are you afraid you're supposed to?\"" CR CR>
    <TELL "(You could say HOPING, or AFRAID, or UNSURE.)" CR>>

<SYNTAX HOPING = V-HOPING>
<VERB-SYNONYM HOPING HOPE HOPEFUL>
<SYNTAX AFRAID = V-AFRAID>
<VERB-SYNONYM AFRAID SCARED>
<SYNTAX DUNNO = V-DUNNO>
<SYNTAX UNSURE = V-DUNNO>
<VERB-SYNONYM UNSURE IDK>

<ROUTINE ANSWER-OK? ()
    <COND (<AND ,ASKED-BY <IN? ,ASKED-BY ,HERE>> <RTRUE>)>
    <TELL "Nobody's asked you anything. Not out loud." CR>
    <RFALSE>>

<ROUTINE ANSWERED (N)
    <SETG YOUR-ANSWER .N>
    <COND (<==? ,ASKED-BY ,KENJI> <SETG KENJI-LOVE <+ ,KENJI-LOVE 1>>)
          (T <SETG YUI-LOVE <+ ,YUI-LOVE 1>>)>
    <SETG ASKED-BY <>>>

<ROUTINE V-HOPING ()
    <COND (<NOT <ANSWER-OK?>> <RTRUE>)
          (<==? ,ASKED-BY ,KENJI>
           <TELL "\"Hoping,\" you say. Kenji nods slowly. \"Okay. Okay. Then I'll be on voice, Thursday. I'll be there either way, you know. I'll heal whoever shows up.\" He bumps your shoulder with his. It's the most he's touched you all week." CR>)
          (T
           <TELL "\"Hoping,\" you say. Yui writes it down, and then crosses it out, gently, as if it isn't hers to keep. \"Then I hope too,\" she says. \"For you. Not for me. I'd like to keep talking to whoever's there.\"" CR>)>
    <ANSWERED 1>>

<ROUTINE V-AFRAID ()
    <COND (<NOT <ANSWER-OK?>> <RTRUE>)
          (<==? ,ASKED-BY ,KENJI>
           <TELL "\"Afraid,\" you say, and it's a relief to say it. Kenji is quiet for a long time. \"Yeah,\" he says. \"Me too. Of what I'd say if you stayed. Of what I'd say if you didn't.\" He laughs, badly. \"Healers worry. It's the job.\"" CR>)
          (T
           <TELL "\"Afraid,\" you say. Yui nods as if that's the answer she expected, and the one she'd have given. \"Supposed to is a terrible reason,\" she says. \"In every book I've ever read, supposed to is the villain.\"" CR>)>
    <ANSWERED 2>>

<ROUTINE V-DUNNO ()
    <COND (<NOT <ANSWER-OK?>> <RTRUE>)
          (<==? ,ASKED-BY ,KENJI>
           <TELL "\"I don't know,\" you say. \"Honestly. I don't know.\" Kenji lets out a breath. \"Good,\" he says. \"I mean, not good. But if you'd known, I'd have been worried. Nobody knows anything. I don't know what spec to play half the time.\"" CR>)
          (T
           <TELL "\"I don't know,\" you say. Yui smiles, properly, for the first time today. \"That's the most honest thing anyone's said to me all week,\" she says, and writes it at the bottom of the list, and underlines it." CR>)>
    <ANSWERED 3>>

<ROUTINE ASK-OUT (WHO "AUX" LOVE)
    <SET LOVE <COND (<==? .WHO ,KENJI> ,KENJI-LOVE) (T ,YUI-LOVE)>>
    <COND (<==? ,DATE .WHO>
           <TELL "\"Park gate, Sunday, six,\" says " D .WHO ". \"I haven't forgotten.\"" CR>)
          (,DATE
           <TELL D .WHO " smiles. \"Everyone goes to Sakura Night. I'll see you there.\" (You're already meeting " D ,DATE ".)" CR>)
          (<==? ,DAY 7>
           <TELL "\"It's tonight!\" says " D .WHO ". \"I'm here, aren't I?\"" CR>)
          (<L? .LOVE 4>
           <TELL "\"Sakura Night? Everyone goes,\" says " D .WHO ". ">
           <COND (<==? .WHO ,KENJI>
                  <TELL "\"The engineering club makes a giant dragon lantern every year, and every year it sinks. I go to watch it sink.\"">)
                 (T
                  <TELL "\"I always look for the ones from the primary school. The children write their wishes on them, and the spelling is wonderful.\"">)>
           <TELL " Then: \"Maybe I'll see you there.\" It isn't a yes. Not yet." CR>)
          (T
           <SETG DATE .WHO>
           <COND (<==? .WHO ,KENJI>
                  <TELL "Kenji opens his mouth, shuts it, and opens it again. \"With me? Like... with me?\" He nods about nine times. \"Park gate. Sunday. Six. I'll be there at five.\"" CR>)
                 (T
                  <TELL "Yui goes pink to the roots of her hair. \"I'd like that,\" she says. \"I've never gone with anyone. Park gate, Sunday, six?\"" CR>)>)>>

<ROUTINE LANTERN-SCENE ()
    <COND (,LANTERNS-LIT <RFALSE>)>
    <SETG LANTERNS-LIT T>
    <CRLF>
    <TELL "Nine o'clock. All along the river, people kneel at the water's edge and let their lanterns go, and the river fills with them: hundreds of little pink and gold lights, turning slowly, carrying everybody's wishes out to sea. Somebody's grandmother is crying. Somebody's boyfriend is pretending not to." CR>
    <COND (,DATE
           <COND (<==? ,DATE ,KENJI> <SETG KENJI-LOVE <+ ,KENJI-LOVE 2>>)
                 (T <SETG YUI-LOVE <+ ,YUI-LOVE 2>>)>
           <TELL CR D ,DATE " is beside you, as promised, close enough that your sleeves touch. If you're going to say something, it's now: CONFESS TO " D ,DATE ", or say nothing at all." CR>)
          (T
           <TELL CR "Kenji and Yui are here too, a little way along the bank. If you're going to say something to anyone, it's now." CR>)>>

<ROUTINE CONFESS (WHO "AUX" LOVE)
    <COND (,CONFESSED
           <TELL "You've said what you had to say." CR>
           <RTRUE>)
          (<OR <N==? ,DAY 7> <N==? ,HERE ,PARK>>
           <TELL "Not here. Not like this. There's a night for this, with lanterns on the river: Sunday." CR>
           <RTRUE>)
          (<NOT ,LANTERNS-LIT>
           <TELL "Not yet. Wait for the lanterns, at nine." CR>
           <RTRUE>)>
    <SETG CONFESSED T>
    <SETG ANSWERER .WHO>
    <SET LOVE <COND (<==? .WHO ,KENJI> ,KENJI-LOVE) (T ,YUI-LOVE)>>
    <COND (<NOT <OR <AND <==? .WHO ,KENJI> ,KENJI-TOLD> <AND <==? .WHO ,YUI> ,YUI-TOLD>>>
           <TELL "You tell them everything, first: the rain, the machine, the pink sweet, who you were. It all comes out in a rush. They listen to every word." CR CR>
           <COND (<==? .WHO ,KENJI> <SETG KENJI-TOLD T>) (T <SETG YUI-TOLD T>)>)>
    <TELL "\"I like you,\" you say. \"I really, really like you.\"" CR CR>
    <COND (<G=? .LOVE 8>
           <SETG ANSWER 3>
           <SETG SCORE <+ ,SCORE 10>>
           <COND (<==? .WHO ,KENJI>
                  <TELL "Kenji looks at you in the lantern light for a long moment. \"I think I've liked you since the first day,\" he says. \"Since before I knew it was you. And then I knew it was you, and it was worse. Better. I don't know.\" He takes your hand, carefully, like it might break. \"Yes. Whatever this is. Yes.\"" CR>)
                 (T
                  <TELL "Yui is crying a little, the way she does at the end of books. \"I always wanted someone to say that to me,\" she says. \"Under the lanterns, like in a story.\" She takes your hand. \"Yes. Me too. Yes.\"" CR>)>)
          (<G=? .LOVE 4>
           <SETG ANSWER 2>
           <COND (<==? .WHO ,KENJI>
                  <TELL "\"You're my best friend,\" Kenji says, gently. \"In any body. I don't want to mess that up. Is that... is that okay?\" It is. It's almost more." CR>)
                 (T
                  <TELL "\"I'm so happy you told me,\" Yui says, holding your hand. \"Can we... can we be best friends first? I've never had one.\"" CR>)>)
          (T
           <SETG ANSWER 1>
           <COND (<==? .WHO ,KENJI>
                  <TELL "Kenji looks miserable. \"I'm sorry. I don't... I can't see you like that. I'm sorry.\"" CR>)
                 (T
                  <TELL "\"I'm sorry,\" Yui whispers. \"I don't feel that way. I wish I did.\"" CR>)>)>
    <TELL CR "The lanterns drift away round the bend of the river. The moon is up. At midnight, it's full. (When you're ready, go home and SLEEP.)" CR>>

;"==========================================================================="
;" Professor Kuroda"
;"==========================================================================="

<OBJECT KURODA
    (DESC "Professor Kuroda")
    (SYNONYM KURODA PROFESSOR PROF)
    (ADJECTIVE PROFESSOR)
    (FLAGS PERSONBIT NARTICLEBIT)
    (ACTION KURODA-F)>

<ROUTINE KURODA-F ()
    <COND (<==? ,WINNER ,KURODA> <ORDER ,KURODA>)
          (<VERB? EXAMINE>
           <TELL "Professor Kuroda, chemistry: tall, grey, and precise, in a lab coat with a fountain pen in every pocket. Students fear him. He seems to find this efficient." CR>)
          (<VERB? TALK-TO> <KURODA-TALK>)
          (<VERB? GIVE>
           <COND (<==? ,PRSO ,PINK-CAPSULE> <CAPSULE-TO-KURODA>)
                 (<==? ,PRSO ,BLUE-CAPSULE> <KURODA-BLUE-SCENE>)
                 (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <TELL "Kuroda accepts the pudding as if it were a sample, and puts it in the lab fridge, next to something labelled DANGER." CR>)
                 (T <TELL "\"I do not accept bribes,\" says Kuroda, \"under thirty thousand yen.\"" CR>)>)
          (<AND <VERB? TELL-ABOUT ASK-ABOUT> <==? ,PRSO ,KURODA>>
           <COND (<EQUAL? ,PRSI ,PERIOD-TOPIC ,PAD-PACKET ,PILL-STRIP> <PERIOD-TALK ,KURODA>)
                 (<==? ,PRSI ,TRUTH> <KURODA-TRUTH>)
                 (<EQUAL? ,PRSI ,TANUKI-TOPIC> <KURODA-TANUKI>)
                 (<EQUAL? ,PRSI ,CAPSULE-TOPIC ,PINK-CAPSULE>
                  <COND (<AND ,KURODA-TOLD <IN? ,PINK-CAPSULE ,PLAYER>> <CAPSULE-TO-KURODA>)
                        (T <KURODA-TALK>)>)
                 (<==? ,PRSI ,BLUE-CAPSULE> <KURODA-BLUE-SCENE>)
                 (<==? ,PRSI ,RAIN-TOPIC>
                  <COND (,GOT-GRANT <TELL "Kuroda consults his phone. \"" > <RAIN-FORECAST> <TELL "\"" CR>)
                        (T <TELL "\"I am a chemist,\" says Kuroda, \"not a weatherman.\"" CR>)>)
                 (T <TELL "\"Outside my field,\" says Kuroda." CR>)>)>>

<ROUTINE KURODA-TRUTH ()
    <COND (,KURODA-TOLD <TELL "\"I heard you the first time,\" says Kuroda. \"I have a very good memory. It is a curse.\"" CR>)
          (T
           <SETG KURODA-TOLD T>
           <TELL "You tell Professor Kuroda everything: the rain, the machine, the pink sweet. He listens without interrupting, which nobody has ever seen him do." CR CR>
           <TELL "\"Last year,\" he says, \"a boy sat in the fourth row of my lectures and never once looked me in the eye. You have the same handwriting. You make the same mistake with significant figures.\" He takes off his glasses. \"Do you still have the capsule?\"" CR>)>>

<ROUTINE KURODA-TALK ()
    <COND (<AND <==? ,CURE 4> <NOT ,KURODA-BLUE> <IN? ,BLUE-CAPSULE ,PLAYER>>
           <KURODA-BLUE-SCENE>)
          (<G=? ,CURE 4>
           <TELL "\"Midnight on the twenty-sixth,\" says Kuroda. \"Whatever you choose, come and tell me. For the paper I'll never publish.\"" CR>)
          (<AND <==? ,CURE 3> ,GOT-GRANT>
           <TELL "\"The alley. After nine. Bring back data.\"" CR>)
          (<==? ,CURE 3> <KURODA-TANUKI>)
          (<==? ,CURE 2>
           <TELL "\"Folklore, I told you. Ask someone old about the TANUKI. And then come back and tell me everything, for the paper I'll never publish.\"" CR>)
          (<==? ,CURE 1>
           <COND (<G=? ,DAY ,ANALYSIS-DAY> <KURODA-RESULT>)
                 (T <TELL "\"The spectrometer is thinking,\" says Kuroda. \"Come back tomorrow.\"" CR>)>)
          (<NOT ,KURODA-TOLD>
           <TELL "Kuroda looks at you over his glasses. \"A capsule? What capsule? You look like a student with a very strange story. Tell me the TRUTH, and I might listen.\"" CR>)
          (<IN? ,PINK-CAPSULE ,PLAYER> <CAPSULE-TO-KURODA>)
          (T <TELL "\"The capsule,\" says Kuroda, holding out his hand. \"Bring it to me.\"" CR>)>>

<ROUTINE CAPSULE-TO-KURODA ()
    <COND (<NOT ,KURODA-TOLD>
           <TELL "\"A sweet wrapper,\" says Kuroda. \"Very nice. Why are you giving me a sweet wrapper? Tell me the TRUTH.\"" CR>)
          (<G=? ,CURE 1> <TELL "\"I already have it,\" says Kuroda." CR>)
          (T
           <REMOVE ,PINK-CAPSULE>
           <SETG CURE 1>
           <SETG ANALYSIS-DAY <+ ,DAY 1>>
           <SETG SCORE <+ ,SCORE 5>>
           <TELL "You hand over the pink capsule. Kuroda holds it up to the light with tweezers, sniffs it, and puts it in a little glass box as if it might bite. \"Tomorrow,\" he says. \"Come back to the lab.\"" CR>)>>

<ROUTINE KURODA-RESULT ()
    <SETG CURE 2>
    <SETG SCORE <+ ,SCORE 5>>
    <TELL "THE ANALYSIS" CR CR>
    <TELL "Kuroda hands you a printout. Most of it is sugar, citric acid, and cherry flavouring E-something. At the bottom, where the strangest peak should be, his spectrometer has printed, very neatly, a little drawing of a leaf." CR CR>
    <TELL "\"I have run it nine times,\" he says. \"Nine. It is a leaf every time.\" He takes his glasses off. \"In my professional opinion, this is not chemistry. It is folklore. A leaf on the head is how a tanuki changes shape, in the old stories. Ask someone old about the TANUKI. And then,\" he adds, \"come back and tell me EVERYTHING.\"" CR>>

<ROUTINE KURODA-TANUKI ()
    <COND (<L? ,CURE 2>
           <TELL "\"Tanuki?\" says Kuroda. \"I am a chemist.\"" CR>)
          (<==? ,CURE 2>
           <TELL "\"Ask someone OLD,\" says Kuroda. \"I am merely venerable.\"" CR>)
          (,GOT-GRANT
           <TELL "\"The alley. After nine. Bring back data.\"" CR>)
          (T
           <SETG GOT-GRANT T>
           <SETG YEN <+ ,YEN 50>>
           <SETG SCORE <+ ,SCORE 5>>
           <TELL "THE PROFESSOR" CR CR>
           <TELL "Kuroda listens to the whole legend with his eyes shut. When you get to the machine in the alley, he opens them." CR CR>
           <TELL "\"A vending machine,\" he says. \"Of course. Even folklore has gone cashless.\" He takes out his wallet and counts five thousand yen onto the lab bench, note by note. \"A research grant. For the data. You will tell me EVERYTHING: the colour of the light, the noise of the handle, whether it takes coins.\"" CR CR>
           <TELL "He taps his phone. \"And I have checked the forecast, since nobody else in this story seems to have thought of it. ">
           <RAIN-FORECAST>
           <TELL "\"" CR>)>>

<ROUTINE KURODA-BLUE-SCENE ()
    <COND (,KURODA-BLUE
           <TELL "\"It's yours,\" says Kuroda. \"I told you.\"" CR>)
          (T
           <SETG KURODA-BLUE T>
           <TELL "THE BLUE CAPSULE" CR CR>
           <TELL "Kuroda holds the blue capsule up to the window with tweezers for a full minute. Then, very carefully, he gives it back." CR CR>
           <TELL "\"I could analyse it,\" he says. \"And it would be gone, and I'd have a printout with a leaf on it, and you'd have nothing. No.\" He sits down on a lab stool, which creaks." CR CR>
           <TELL "\"Chemistry can tell you what's in a thing. It cannot tell you what to do with it. That part is yours.\" He polishes his glasses, which don't need it. \"For what it's worth: the student who sat in my lectures last year never once looked me in the eye. You do. Whichever way you go on the twenty-sixth, take that with you.\"" CR>)>>

;"==========================================================================="
;" The shopping street"
;"==========================================================================="

<ROOM MAIN-STREET
    (IN ROOMS)
    (DESC "Shopping Street")
    (FLAGS LIGHTBIT)
    (NORTH TO HEIGHTS)
    (EAST TO SUNNYMART)
    (WEST TO PHARMACY)
    (SOUTH TO LOWER-STREET)
    (ACTION MAIN-STREET-F)>

<ROUTINE MAIN-STREET-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Sakuragaoka's shopping street, under a long glass arcade. SunnyMart's green sign glows to the east; Kusuri-ya, the old pharmacy, is west. The street runs on south towards the river, and north back to Sakura Heights.">
           <SKY>
           <CRLF>)>>

<ROOM SUNNYMART
    (IN ROOMS)
    (DESC "SunnyMart")
    (FLAGS LIGHTBIT)
    (WEST TO MAIN-STREET)
    (OUT TO MAIN-STREET)
    (GLOBAL TOILET SHOP-PADS)
    (ACTION SUNNYMART-F)>

<ROUTINE SUNNYMART-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A bright little convenience store that plays the same jingle every time the door opens. Onigiri, magazines, a hot cabinet of fried chicken, and, by the till, a bucket of clear plastic umbrellas and a fridge of custard puddings. The street is west." CR>)>>

<OBJECT TANAKA
    (IN SUNNYMART)
    (DESC "Mr. Tanaka")
    (SYNONYM TANAKA MANAGER)
    (ADJECTIVE MR MISTER)
    (FLAGS PERSONBIT NARTICLEBIT)
    (ACTION TANAKA-F)>

<ROUTINE TANAKA-F ()
    <COND (<==? ,WINNER ,TANAKA> <ORDER ,TANAKA>)
          (<VERB? EXAMINE>
           <TELL "Mr. Tanaka, the manager of SunnyMart: round, cheerful, and wearing a SunnyMart cap over a SunnyMart bandana. He has never been seen anywhere else." CR>)
          (<VERB? TALK-TO>
           <COND (,HIRED <TELL "\"Five till nine!\" says Mr. Tanaka. \"Any evening but Sunday! Say WORK when you're ready!\"" CR>)
                 (T <TELL "\"Welcome to SunnyMart!\" says Mr. Tanaka. \"Looking for a JOB? You look like you're looking for a job.\"" CR>)>)
          (<AND <VERB? ASK-ABOUT TELL-ABOUT> <==? ,PRSO ,TANAKA>>
           <COND (<==? ,PRSI ,JOB-TOPIC>
                  <COND (,HIRED <TELL "\"You've got one!\" says Mr. Tanaka. \"Five till nine!\"" CR>)
                        (T
                         <SETG HIRED T>
                         <TELL "Mr. Tanaka looks at you very seriously. \"Can you smile?\"" CR CR>
                         <TELL "You smile. It's a bit wobbly." CR CR>
                         <TELL "\"Hired!\" says Mr. Tanaka. \"Five till nine, any evening but Sunday. Eleven hundred yen an hour. Come in this evening and say WORK.\"" CR>)>)
                 (<==? ,PRSI ,RAIN-TOPIC> <TELL "\"Umbrellas, six hundred yen!\" says Mr. Tanaka, delighted. \"Rain is good for business!\"" CR>)
                 (<EQUAL? ,PRSI ,TANUKI-TOPIC> <TELL "\"Sales of sake always go up near the tanuki statue,\" says Mr. Tanaka. \"I don't ask why.\"" CR>)
                 (T <TELL "\"Welcome to SunnyMart!\" says Mr. Tanaka, which is no help." CR>)>)>>

<ROUTINE V-WORK ()
    <COND (<==? ,HERE ,MAID-CAFE> <MAID-WORK>)
          (<N==? ,HERE ,SUNNYMART>
           <TELL "You don't work here. (Mr. Tanaka at SunnyMart hires anyone who can smile, and Chouchou at Ribbon Maid Cafe hires anyone who sparkles.)" CR>)
          (<NOT ,HIRED>
           <TELL "\"You don't work here yet!\" says Mr. Tanaka. \"Ask me about a JOB!\"" CR>)
          (<==? ,DAY 7>
           <TELL "\"Sunday!\" says Mr. Tanaka. \"Go to Sakura Night! Shoo!\"" CR>)
          (<==? ,WORKED-DAY ,DAY>
           <TELL "You've already done today's shift." CR>)
          (<==? ,PHASE ,PH-DAY>
           <TELL "\"Five till nine!\" says Mr. Tanaka. \"Come back this evening!\" (Or WAIT FOR EVENING.)" CR>)
          (<==? ,PHASE ,PH-NIGHT>
           <TELL "\"Too late!\" says Mr. Tanaka. \"Five till nine! Tomorrow!\"" CR>)
          (T
           <SETG WORKED-DAY ,DAY>
           <SETG SHIFTS <+ ,SHIFTS 1>>
           <SETG YEN <+ ,YEN 44>>
           <COND (<==? ,SHIFTS 1>
                  <SETG SCORE <+ ,SCORE 5>>
                  <TELL "Mr. Tanaka gives you a green apron and a name badge that says TRAINEE. You learn the till, the chicken cabinet, and the jingle, which you will hear in your dreams. Your smile gets less wobbly at about seven. A man buys forty onigiri and nothing else." CR>)
                 (<==? ,SHIFTS 2>
                  <TELL "Your second shift. You know where everything is now. A regular calls you \"young lady\" four times and you only flinch twice. Mr. Tanaka says you're a natural." CR>)
                 (T
                  <TELL "Another shift: stocking shelves, warming chicken, smiling. The jingle plays two hundred and eleven times. You count." CR>)>
           <TELL CR "At nine you hang up your apron. Four hours: ">
           <PRINT-YEN 44>
           <TELL ". You have ">
           <PRINT-YEN ,YEN>
           <TELL " now." CR CR>
           <SET-PHASE ,PH-NIGHT>)>>

<OBJECT UMBRELLA
    (IN SUNNYMART)
    (DESC "umbrella")
    (SYNONYM UMBRELLA BROLLY)
    (ADJECTIVE CLEAR PLASTIC)
    (FLAGS TAKEBIT VOWELBIT)
    (PRICE 6)
    (GDESC "A clear plastic umbrella, the kind everyone in Japan owns forty of and can never find.")
    (ACTION SHOP-ITEM-F)>

<OBJECT PUDDING
    (IN SUNNYMART)
    (DESC "custard pudding")
    (SYNONYM PUDDING CUSTARD PURIN)
    (ADJECTIVE CUSTARD)
    (FLAGS TAKEBIT EDIBLEBIT)
    (PRICE 2)
    (GDESC "A little cup of custard pudding with caramel on top. Mika's favourite. Possibly everyone's.")
    (ACTION SHOP-ITEM-F)>

<ROUTINE SHOP-ITEM-F ()
    <COND (<SALE-CHECK> <RTRUE>)
          (<VERB? EXAMINE> <TELL <GETP ,PRSO ,P?GDESC> CR>)
          (<AND <VERB? EAT> <==? ,PRSO ,PUDDING>>
           <REMOVE ,PUDDING>
           <TELL "You eat the pudding. It's wonderful. Somewhere, Mika senses a disturbance in the force." CR>)
          (<AND <VERB? OPEN> <==? ,PRSO ,UMBRELLA>>
           <TELL "You put the umbrella up. Fwump." CR>)>>

<ROOM PHARMACY
    (IN ROOMS)
    (DESC "Kusuri-ya")
    (FLAGS LIGHTBIT)
    (EAST TO MAIN-STREET)
    (OUT TO MAIN-STREET)
    (GLOBAL SHOP-PADS)
    (ACTION PHARMACY-F)>

<ROUTINE PHARMACY-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Kusuri-ya, the old pharmacy: wooden drawers to the ceiling, each labelled in faded brush-writing, a smell of camphor and ginger, and a cat asleep on the scales. The street is east." CR>)>>

<OBJECT SATO
    (DESC "Mrs. Sato")
    (SYNONYM SATO PHARMACIST LADY WOMAN)
    (ADJECTIVE MRS OLD)
    (FLAGS PERSONBIT FEMALEBIT NARTICLEBIT)
    (ACTION SATO-F)>

<ROUTINE LEARN-LEGEND ()
    <COND (<L? ,CURE 3>
           <SETG CURE 3>
           <SETG SCORE <+ ,SCORE 5>>)>>

;"Mrs. Sato's own tanuki story: her mother's cousin Haru"
<GLOBAL SATO-TOLD <>>

<ROUTINE SATO-STORY ()
    <COND (,SATO-TOLD
           <TELL "\"Haruko used to say the tanuki never cheated anybody,\" says Mrs. Sato. \"He just doesn't understand why it's hard. To him, it's only a coat.\" She pours you another cup of tea you didn't notice her making." CR>
           <RTRUE>)>
    <SETG SATO-TOLD T>
    <TELL "Mrs. Sato puts the kettle on behind the counter and doesn't say anything until the tea is made." CR CR>
    <TELL "\"My mother had a cousin called Haru,\" she says. \"A fisherman's boy, all elbows. One wet April he put a hundred yen in a machine that wasn't there the day before, and in the morning there was a girl in his bed, and his mother screamed, and his sister was delighted.\" She looks at you over her glasses, and you look at your tea." CR CR>
    <TELL "\"Haru saved up the ten thousand. It took all month. On the last night before the full moon she went to the alley in the rain with the money in her hand, and she stood in front of that machine until it was light, and she never pressed the button. I don't know why. I don't think she did either.\"" CR CR>
    <TELL "\"Haruko ran the tobacconist's on Station Road for fifty years. She taught me to ride a bicycle. Was she happy? Most days. Like anyone.\" Mrs. Sato sips her tea. \"People always ask whether the tanuki can give them their old life back. Nobody ever asks whether their old life will still be waiting for them when they get there.\"" CR>>

<ROUTINE SATO-F ()
    <COND (<==? ,WINNER ,SATO> <ORDER ,SATO>)
          (<VERB? EXAMINE>
           <TELL "Old Mrs. Sato, the pharmacist: tiny, sharp-eyed, and older than most of the drawers. She has lived in Sakuragaoka all her life, and remembers all of it." CR>)
          (<VERB? TALK-TO>
           <TELL "Old Mrs. Sato peers at you over her glasses. \"A new face,\" she says. \"Lovely hair. Something for a headache? Something for a heartache? I have both. The second is mostly tea.\"" CR>)
          (<VERB? GIVE>
           <COND (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <TELL "\"For me?\" Mrs. Sato is enchanted. \"Nobody brings old ladies pudding. Nobody brings anyone pudding any more.\"" CR>)
                 (T <TELL "\"Keep it, dear,\" says Mrs. Sato." CR>)>)
          (<AND <VERB? ASK-ABOUT TELL-ABOUT> <==? ,PRSO ,SATO>>
           <COND (<EQUAL? ,PRSI ,PERIOD-TOPIC ,PAD-PACKET ,PILL-STRIP> <PERIOD-TALK ,SATO>)
                 (<AND <G=? ,CURE 3>
                       <EQUAL? ,PRSI ,TANUKI-TOPIC ,CAPSULE-TOPIC ,PINK-CAPSULE ,STATUE ,BLUE-CAPSULE ,KENTA-TOPIC>>
                  <SATO-STORY>)
                 (<EQUAL? ,PRSI ,TANUKI-TOPIC ,CAPSULE-TOPIC ,PINK-CAPSULE ,STATUE>
                  <TELL "\"The tanuki of Sakuragaoka? Oh, dear. My mother used to say: on rainy nights he sets up his machine in the alley behind Sakura Heights, after nine. A new you is a hundred yen. Your old self costs more: ten thousand, she said, though prices go up. And it has to be by the full moon, or it sticks. Ask him yourself, if you find him. He likes a chat. He likes a sweet.\"" CR CR>
                  <TELL "She pauses with her hand on a drawer. \"There's more to it than prices, mind. Ask me again some time, when I've got the kettle on.\"" CR>
                  <LEARN-LEGEND>)
                 (<==? ,PRSI ,RAIN-TOPIC>
                  <TELL "\"My knees say ">
                  <RAIN-FORECAST>
                  <TELL "\" She pats her knees. \"They're never wrong.\"" CR>)
                 (<==? ,PRSI ,TRUTH> <TELL "Mrs. Sato listens, and nods, and doesn't seem surprised at all. \"Ask me about the TANUKI, dear,\" she says." CR>)
                 (<EQUAL? ,PRSI ,FESTIVAL ,NIGHT-TOPIC> <TELL "\"My first Sakura Night, I was six,\" says Mrs. Sato, \"and I leaned out so far to push my lantern off that I went in after it. My father fished me out by the collar. I'd made a wish, you see, and I wanted to make sure it went.\" She smiles. \"Twelve years later I met my husband under the lanterns. He was a terrible dancer. Fifty-one years. So I suppose it went.\"" CR>)
                 (T <TELL "\"At my age, dear, I've forgotten more than that,\" says Mrs. Sato." CR>)>)>>

<ROOM LOWER-STREET
    (IN ROOMS)
    (DESC "Bottom of the Shopping Street")
    (FLAGS LIGHTBIT)
    (NORTH TO MAIN-STREET)
    (EAST TO SECOND-CHANCE)
    (WEST TO STATION-ROAD)
    (SOUTH TO PARK)
    (ACTION LOWER-STREET-F)>

<ROUTINE LOWER-STREET-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The bottom of the shopping street, where the arcade gives out. Second Chance, a secondhand clothes shop with a rail of bargains outside, is east. Station Road, all neon, runs off west. South, the cherry trees of the riverside park, and north, the rest of the street.">
           <SKY>
           <CRLF>)>>

<ROOM SECOND-CHANCE
    (IN ROOMS)
    (DESC "Second Chance")
    (FLAGS LIGHTBIT)
    (WEST TO LOWER-STREET)
    (OUT TO LOWER-STREET)
    (GLOBAL MIRROR)
    (ACTION SECOND-CHANCE-F)>

<ROUTINE SECOND-CHANCE-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A narrow shop packed with rails of other people's clothes, sorted by colour, so the whole place is a rainbow. There's a fitting room with a velvet curtain at the back, where you can change. The street is west." CR>)>>

<OBJECT GORO
    (DESC "Goro")
    (SYNONYM GORO OWNER)
    (FLAGS PERSONBIT NARTICLEBIT)
    (ACTION GORO-F)>

<ROUTINE GORO-F ()
    <COND (<==? ,WINNER ,GORO> <ORDER ,GORO>)
          (<VERB? EXAMINE>
           <TELL "Goro, of Second Chance: big, bearded, and gentle, with a tape measure round his neck and a mended cardigan with elbow patches." CR>)
          (<VERB? TALK-TO>
           <TELL "\"Everything here's had one owner already,\" says Goro. \"Hand-me-downs, I call them. Good clothes deserve a second life.\" He looks at you, kindly. \"So do people.\"" CR>)
          (<AND <VERB? ASK-ABOUT TELL-ABOUT> <==? ,PRSO ,GORO>>
           <COND (<==? ,PRSI ,GOWN>
                  <TELL "\"Princess Seren's Moonveil gown,\" says Goro. \"From that game. Somebody made it for a cosplay contest and never wore it. Four thousand yen, and it took her a year.\"" CR>)
                 (<==? ,PRSI ,BUNNY-TEE> <TELL "\"Twelve hundred,\" says Goro. \"It wants a cute skirt.\"" CR>)
                 (<EQUAL? ,PRSI ,FESTIVAL ,NIGHT-TOPIC>
                  <TELL "Goro smiles. \"There was a girl who bought a yukata here every April for five years,\" he says. \"A different one each time, and she never went. Every year she'd say, next year. Last spring she came in and sold me all five.\" He shows you a rail at the back: five yukata, in five colours. \"Said she'd finally gone, and found out she only needed the one she was wearing.\"" CR>)
                 (T <TELL "Goro shrugs a big, slow shrug." CR>)>)>>

<ROOM PARK
    (IN ROOMS)
    (DESC "Riverside Park")
    (FLAGS LIGHTBIT)
    (NORTH TO LOWER-STREET)
    (ACTION PARK-F)>

<ROUTINE PARK-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <COND (<AND <==? ,DAY 7> <G=? ,PHASE ,PH-EVENING>>
                  <TELL "Sakura Night. The park is full: paper lanterns strung through the cherry trees, food stalls selling takoyaki and candied apples, everyone in yukata, and the river sliding by, dark and slow, waiting.">
                  <COND (,LANTERNS-LIT <TELL " The river is full of floating lanterns now, pink and gold, turning slowly as they go.">)
                        (T <TELL " The lanterns go on the river at nine.">)>
                  <TELL " The street is north." CR>)
                 (T
                  <TELL "A long park by the river, under an avenue of cherry trees in full bloom. Petals float on the water and pile up in drifts along the path. The street is north.">
                  <SKY>
                  <CRLF>)>)
          (<AND <==? .RARG ,M-ENTER> <==? ,DAY 7> <==? ,PHASE ,PH-NIGHT>>
           <LANTERN-SCENE>
           <RFALSE>)>>

<OBJECT TREES
    (IN PARK)
    (DESC "cherry trees")
    (SYNONYM TREES TREE BLOSSOM PETALS)
    (ADJECTIVE CHERRY)
    (FLAGS NDESCBIT PLURALBIT)
    (ACTION TREES-F)>

<ROUTINE TREES-F ()
    <COND (<VERB? EXAMINE>
           <TELL "Cherry trees in full bloom. Three weeks of blossom, and then it's gone. That's the point, Yui would say." CR>)
          (<VERB? TAKE> <TELL "You catch a petal and keep it." CR>)>>

<OBJECT RIVER
    (IN PARK)
    (DESC "river")
    (SYNONYM RIVER WATER)
    (FLAGS NDESCBIT)
    (ACTION RIVER-F)>

<ROUTINE RIVER-F ()
    <COND (<VERB? EXAMINE>
           <COND (,LANTERNS-LIT <TELL "The river is full of lanterns, pink and gold, carrying everybody's wishes out to sea." CR>)
                 (T <TELL "Dark and slow, with petals turning on it." CR>)>)
          (<VERB? ENTER SWIM> <TELL "It's April. No." CR>)>>

;"==========================================================================="
;" Station Road: Galaxy Arcade, Ribbon Maid Cafe, Petal Boutique"
;"==========================================================================="

<ROOM STATION-ROAD
    (IN ROOMS)
    (DESC "Station Road")
    (FLAGS LIGHTBIT)
    (EAST TO LOWER-STREET)
    (NORTH TO ARCADE)
    (SOUTH TO MAID-CAFE)
    (WEST TO PETAL)
    (ACTION STATION-ROAD-F)>

<ROUTINE STATION-ROAD-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Station Road, the loud end of town, where the students go: Galaxy Arcade's neon star flickers to the north, a pink awning with a ribbon on it says RIBBON MAID CAFE to the south, and to the west, behind a very clean window, is Petal Boutique, where Mika works. The shopping street is back east.">
           <SKY>
           <CRLF>)>>

<ROOM ARCADE
    (IN ROOMS)
    (DESC "Galaxy Arcade")
    (FLAGS LIGHTBIT)
    (SOUTH TO STATION-ROAD)
    (OUT TO STATION-ROAD)
    (GLOBAL TOILET)
    (ACTION ARCADE-F)>

<ROUTINE ARCADE-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Galaxy Arcade: a dark, carpeted cave of blinking cabinets, rhythm games and the smell of hot electronics and fizzy grape. By the door, a pink crane game full of plushies sits under a sign that says ONE PLAY 100 YEN, GOOD LUCK! At the back, a big two-seat cabinet runs STARFALL: ARENA. The street is south." CR>)>>

<OBJECT CRANE
    (IN ARCADE)
    (DESC "crane game")
    (SYNONYM CRANE CLAW PLUSHIES)
    (ADJECTIVE CRANE PINK CLAW)
    (FLAGS NDESCBIT)
    (ACTION CRANE-F)>

<ROUTINE CRANE-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A glass box full of plushies: cats, rabbits, a startled-looking octopus, and, wedged right at the back, a fat tanuki with a leaf on its head. The claw looks like it couldn't lift a sock." CR>)
          (<VERB? PLAY PUSH TURN-IT USE>
           <COND (<NOT <IN? ,PLUSH ,CRANE-SPOT>>
                  <TELL "You've already won the tanuki. The rest of the plushies look at you reproachfully." CR>)
                 (<L? ,YEN 1> <TELL "One play is a hundred yen, and you haven't got it." CR>)
                 (T
                  <SETG YEN <- ,YEN 1>>
                  <SETG CRANE-TRIES <+ ,CRANE-TRIES 1>>
                  <COND (<OR <G=? ,CRANE-TRIES 3>
                             <AND <IN? ,KENJI ,HERE> <G=? ,CRANE-TRIES 2>>>
                         <MOVE ,PLUSH ,PLAYER>
                         <TELL "You drop a hundred yen in and steer the claw over the tanuki">
                         <COND (<IN? ,KENJI ,HERE> <TELL ", with Kenji at your shoulder whispering \"left, left, LEFT, now\"">)>
                         <TELL ". The claw comes down, closes on the leaf, and, against every law of physics and arcades, lifts. It wobbles all the way to the chute. THUNK." CR CR>
                         <TELL "You have a fat tanuki plushie with a leaf on its head." CR>)
                        (T
                         <TELL "A hundred yen. The claw swings down, brushes the tanuki's leaf lovingly, and comes up with nothing. ">
                         <COND (<IN? ,KENJI ,HERE> <TELL "\"It's rigged,\" Kenji says. \"Again. Go left.\"" CR>)
                               (T <TELL "It always does that the first time, people say." CR>)>)>)>)
          (<VERB? ATTACK> <TELL "A man in a Galaxy Arcade waistcoat clears his throat at you." CR>)>>

<OBJECT CRANE-SPOT>

<OBJECT PLUSH
    (IN CRANE-SPOT)
    (DESC "tanuki plushie")
    (SYNONYM PLUSHIE PLUSH TOY TANUKI)
    (ADJECTIVE FAT TANUKI PLUSH)
    (FLAGS TAKEBIT)
    (ACTION PLUSH-F)>

<ROUTINE PLUSH-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A fat tanuki plushie with a leaf on its head and a very smug face. Kenji has been trying to win it all week." CR>)
          (<VERB? RUB KISS> <TELL "It's very soft. It looks smug about that too." CR>)>>

<OBJECT CABINET
    (IN ARCADE)
    (DESC "STARFALL: ARENA cabinet")
    (SYNONYM CABINET ARENA MACHINE GAME STARFALL)
    (ADJECTIVE STARFALL ARENA TWO-SEAT BIG ARCADE)
    (FLAGS NDESCBIT)
    (ACTION CABINET-F)>

<ROUTINE CABINET-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A big two-seat cabinet running STARFALL: ARENA, the arcade spin-off, with a joystick and a ring of buttons for each player. The high-score table is all KENJI, and at the very top, from last month, IRONBARK." CR>)
          (<VERB? PLAY USE PUSH>
           <COND (<IN? ,KENJI ,HERE>
                  <COND (<==? ,KENJI-PLAYED ,DAY>
                         <TELL "You play another round with Kenji. You win. You always win, together." CR>)
                        (T
                         <SETG KENJI-PLAYED ,DAY>
                         <SETG KENJI-LOVE <+ ,KENJI-LOVE 1>>
                         <TELL "You slide into the second seat. Kenji blinks, then grins and feeds in two coins. You take the tank, out of habit; he heals, out of habit; and for three rounds you are the best team in Galaxy Arcade, which a small crowd gathers to confirm." CR CR>
                         <COND (,KENJI-TOLD
                                <TELL "\"Just like old times,\" he says, and bumps your shoulder with his." CR>)
                               (T
                                <TELL "Kenji takes his hands off the stick. \"You hold aggro exactly like Kenta,\" he says slowly. \"EXACTLY like Kenta.\" He looks at you for a long moment, then shakes his head. \"Must run in the family.\"" CR>)>)>)
                 (T <TELL "You play a round alone and top the table as KANA. It isn't the same without a healer." CR>)>)>>

<ROOM MAID-CAFE
    (IN ROOMS)
    (DESC "Ribbon Maid Cafe")
    (FLAGS LIGHTBIT)
    (NORTH TO STATION-ROAD)
    (OUT TO STATION-ROAD)
    (GLOBAL TOILET)
    (ACTION MAID-CAFE-F)>

<ROUTINE MAID-CAFE-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Ribbon Maid Cafe: pink walls, white lace, a cat calendar behind the counter, and a menu where everything comes with a heart drawn on it. Maids in frilled aprons glide between the tables saying \"welcome home!\" The street is north." CR>)
          (<AND <==? .RARG ,M-ENTER> <IN? ,YUI ,HERE> <NOT ,YUI-MAID-SEEN>>
           <SETG YUI-MAID-SEEN T>
           <SETG YUI-LOVE <+ ,YUI-LOVE 1>>
           <TELL "\"Welcome home, mist...\" The maid at the door, in a frilled apron with a big pink ribbon in her hair, stops halfway through her bow. It's Yui. She goes white, then pink, then a colour beyond pink." CR CR>
           <TELL "\"Please,\" she whispers, \"PLEASE don't tell Kenji. Or anyone. Or the literature department. Or my mother.\" She pushes her glasses up. \"It pays for books,\" she says, with dignity, and shows you to a table." CR CR>)>>

<OBJECT CHOUCHOU
    (DESC "Chouchou")
    (SYNONYM CHOUCHOU MANAGER BUTTERFLY)
    (FLAGS PERSONBIT NARTICLEBIT)
    (ACTION CHOUCHOU-F)>

<ROUTINE CHOUCHOU-F ()
    <COND (<==? ,WINNER ,CHOUCHOU> <ORDER ,CHOUCHOU>)
          (<VERB? EXAMINE>
           <TELL "Chouchou, the manager of Ribbon Maid Cafe: tall, glittering, in a waistcoat embroidered with butterflies, with eyeliner you could cut yourself on." CR>)
          (<VERB? TALK-TO>
           <COND (,MAID-HIRED
                  <TELL "\"My SPARKLE!\" says Chouchou. \"Five till nine, honey. Say WORK and I'll find you an apron.\"" CR>)
                 (T
                  <TELL "\"Welcome home, mistress! ...Oh, honey, you're not a customer, you're a CANDIDATE. I can tell.\" He looks you up and down. \"Ask me about a JOB.\"" CR>)>)
          (<AND <VERB? ASK-ABOUT TELL-ABOUT> <==? ,PRSO ,CHOUCHOU>>
           <COND (<EQUAL? ,PRSI ,PERIOD-TOPIC ,PAD-PACKET ,PILL-STRIP> <PERIOD-TALK ,CHOUCHOU>)
                 (<==? ,PRSI ,JOB-TOPIC>
                  <COND (,MAID-HIRED <TELL "\"You HAVE a job, honey. Five till nine. Say WORK.\"" CR>)
                        (<N==? <OUTFIT-LOOK> ,LK-CUTE>
                         <TELL "\"A maid! Thirteen hundred an hour, five till nine, and TIPS, if you sparkle. But cute is the uniform, honey; sparkle is the job.\" He looks at your outfit. \"Come back CUTE, and we'll talk.\"" CR>)
                        (T
                         <SETG AUDITION T>
                         <TELL "Chouchou claps his hands. \"Cute! Cute is the uniform, honey; sparkle is the job. Thirteen hundred an hour and tips. Audition time.\" He makes a heart with his hands. \"Moe moe KYUN. Hands like a heart. From the diaphragm. Your turn.\" (Say MOE MOE KYUN.)" CR>)>)
                 (<==? ,PRSI ,YUI>
                  <TELL "\"Yui's our best maid, and she'd die if her friends knew,\" says Chouchou. \"Isn't that the sweetest thing?\"" CR>)
                 (<==? ,PRSI ,OMURICE>
                  <TELL "\"Omurice with a ketchup heart, twelve hundred yen,\" says Chouchou. \"The heart is free. The love is extra.\"" CR>)
                 (<==? ,PRSI ,KYUN>
                  <TELL "\"Moe moe KYUN. Hands like a heart. From the diaphragm.\"" CR>)
                 (T <TELL "\"Chouchou,\" he says, apropos of nothing. \"It means butterfly. It means me.\"" CR>)>)>>

<OBJECT OMURICE
    (IN MAID-CAFE)
    (DESC "omurice")
    (SYNONYM OMURICE OMELETTE MENU)
    (ADJECTIVE KETCHUP)
    (FLAGS TAKEBIT EDIBLEBIT VOWELBIT NDESCBIT)
    (PRICE 12)
    (GDESC "Omurice on the menu: an omelette over ketchup rice, with a heart drawn on top in ketchup by your maid. Twelve hundred yen.")
    (ACTION OMURICE-F)>

<ROUTINE OMURICE-F ()
    <COND (<AND <VERB? BUY> <G? <GETP ,OMURICE ,P?PRICE> 0>>
           <COND (<SALE-CHECK>
                  <COND (<0? <GETP ,OMURICE ,P?PRICE>>
                         <REMOVE ,OMURICE>
                         <SERVE-OMURICE>)>
                  <RTRUE>)>)
          (<SALE-CHECK> <RTRUE>)
          (<VERB? EXAMINE> <TELL <GETP ,OMURICE ,P?GDESC> CR>)>>

<ROUTINE SERVE-OMURICE ()
    <CRLF>
    <COND (<IN? ,YUI ,HERE>
           <TELL "Yui brings it, very carefully, and kneels by your table with the ketchup bottle. Her hand shakes a little. She draws a heart on the omelette, and then, after a moment, a smaller one inside it. \"Moe moe kyun,\" she whispers, scarlet, and flees." CR>
           <COND (<NOT ,YUI-OMURICE>
                  <SETG YUI-OMURICE T>
                  <SETG YUI-LOVE <+ ,YUI-LOVE 1>>)>)
          (T
           <TELL "A maid brings it and draws a heart on the omelette in ketchup with the speed of long practice. \"Moe moe kyun!\"" CR>)>
    <TELL "It's delicious. You eat every bite." CR>
    ;"There's always more omurice"
    <PUTP ,OMURICE ,P?PRICE 12>
    <MOVE ,OMURICE ,MAID-CAFE>>

<ROUTINE MAID-WORK ()
    <COND (<NOT ,MAID-HIRED>
           <TELL "\"Honey, you don't work here yet,\" says Chouchou. \"Ask me about a JOB.\"" CR>)
          (<==? ,DAY 7>
           <TELL "\"Sunday? Sakura Night!\" says Chouchou. \"Go and sparkle under the lanterns. Shoo!\"" CR>)
          (<==? ,WORKED-DAY ,DAY>
           <TELL "You've already done a shift today." CR>)
          (<==? ,PHASE ,PH-DAY>
           <TELL "\"Five till nine, honey!\" says Chouchou. (Or WAIT FOR EVENING.)" CR>)
          (<==? ,PHASE ,PH-NIGHT>
           <TELL "\"We're closing, honey. Tomorrow!\"" CR>)
          (T
           <SETG WORKED-DAY ,DAY>
           <SETG SHIFTS <+ ,SHIFTS 1>>
           <SETG MAID-SHIFTS <+ ,MAID-SHIFTS 1>>
           <SETG YEN <+ ,YEN 57>>
           <COND (<==? ,SHIFTS 1> <SETG SCORE <+ ,SCORE 5>>)>
           <TELL "Chouchou ties a frilled apron round your waist and a pink ribbon in your hair, and pushes you out onto the floor. \"Welcome home, master!\" you say, two hundred times. You draw ketchup hearts. You lose at rock-paper-scissors to a salaryman on purpose, which is apparently the job." CR>
           <COND (<IN? ,YUI ,HERE>
                  <SETG YUI-LOVE <+ ,YUI-LOVE 1>>
                  <TELL CR "Yui works the other side of the room. Every time you pass each other with a tray she mouths \"moe moe KYUN\" at you, deadpan, and you nearly drop it. At the end of the night she gives you half her pudding." CR>)>
           <TELL CR "At nine Chouchou counts out your pay: ">
           <PRINT-YEN 52>
           <TELL ", and ">
           <PRINT-YEN 5>
           <TELL " in tips, because you sparkle. You have ">
           <PRINT-YEN ,YEN>
           <TELL " now." CR CR>
           <SET-PHASE ,PH-NIGHT>)>>

<ROOM PETAL
    (IN ROOMS)
    (DESC "Petal Boutique")
    (FLAGS LIGHTBIT)
    (EAST TO STATION-ROAD)
    (OUT TO STATION-ROAD)
    (GLOBAL MIRROR TOILET)
    (ACTION PETAL-F)>

<ROUTINE PETAL-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Petal Boutique: white floors, black rails with very few things on them, and lighting that makes everybody look expensive. A sign says TOUCH WITH YOUR EYES. There's a fitting room behind a silk curtain, where you can change. Station Road is east." CR>)>>

<OBJECT KANZAKI
    (DESC "Ms. Kanzaki")
    (SYNONYM KANZAKI OWNER)
    (ADJECTIVE MS)
    (FLAGS PERSONBIT FEMALEBIT NARTICLEBIT)
    (ACTION KANZAKI-F)>

<ROUTINE KANZAKI-F ()
    <COND (<==? ,WINNER ,KANZAKI> <ORDER ,KANZAKI>)
          (<VERB? EXAMINE>
           <TELL "Ms. Kanzaki, who owns Petal Boutique: all in black, with silver hair cut like a blade and reading glasses on a chain she has never been seen to use." CR>)
          (<VERB? TALK-TO>
           <TELL "\"Welcome to Petal. Touch with your eyes.\" Ms. Kanzaki looks at you over her glasses. \"Kanzaki. I own this shop. Your sister works for me. She talks about you constantly. CONSTANTLY.\"" CR>)
          (<AND <VERB? ASK-ABOUT TELL-ABOUT> <==? ,PRSO ,KANZAKI>>
           <COND (<EQUAL? ,PRSI ,PERIOD-TOPIC ,PAD-PACKET ,PILL-STRIP> <PERIOD-TALK ,KANZAKI>)
                 (<==? ,PRSI ,JOB-TOPIC> <TELL "\"No vacancies. Your sister talks enough for two.\"" CR>)
                 (<==? ,PRSI ,MIKA> <TELL "\"Your sister has the best eye in Sakuragaoka,\" says Ms. Kanzaki, \"and the worst sense of time. Don't tell her I said the first part.\"" CR>)
                 (<EQUAL? ,PRSI ,LACE-BRA ,LACE-KNICKERS ,SLIP-DRESS>
                  <TELL "\"The spring line is silk and black and a little bit dangerous,\" says Ms. Kanzaki. \"Like me.\"" CR>)
                 (T <TELL "Ms. Kanzaki raises one perfectly drawn eyebrow, and that is all." CR>)>)>>

;"==========================================================================="
;" The rest of the flat: the bathroom and Mika's room"
;"==========================================================================="

<ROOM BATHROOM
    (IN ROOMS)
    (DESC "Bathroom")
    (FLAGS LIGHTBIT)
    (EAST TO FLAT)
    (OUT TO FLAT)
    (GLOBAL MIRROR TOILET)
    (ACTION BATHROOM-F)>

<ROUTINE BATHROOM-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The flat's tiny bathroom, all white tiles and steam stains: a toilet with a heated seat and more buttons than a cockpit, a sink crowded with Mika's bottles, a deep square Japanese bathtub, and a mirrored cabinet on the wall (">
           <COND (<FSET? ,BATH-CABINET ,OPENBIT> <TELL "open">) (T <TELL "shut">)>
           <TELL "). The main room is east." CR>)>>

<OBJECT TOILET
    (IN LOCAL-GLOBALS)
    (DESC "toilet")
    (SYNONYM TOILET LOO WC SEAT)
    (ADJECTIVE HEATED)
    (FLAGS NDESCBIT)
    (ACTION TOILET-F)>

<ROUTINE TOILET-F ()
    <COND (<VERB? EXAMINE>
           <COND (<==? ,HERE ,BATHROOM>
                  <TELL "A Japanese toilet with a heated seat and a control panel of eleven buttons, four of which you understand. Mika says the twelfth button is a myth." CR>)
                 (T <TELL "A toilet, in a cubicle, with a hook on the door for your bag." CR>)>)
          (<VERB? USE ENTER SIT-ON> <USE-LOO>)
          (<VERB? PUSH> <TELL "You press a button at random. A jet of warm water hits the back of the bowl, and you leap back with a yelp." CR>)>>

<OBJECT SINK
    (IN BATHROOM)
    (DESC "sink")
    (SYNONYM SINK BASIN TAP BOTTLES SERUMS)
    (FLAGS NDESCBIT)
    (ACTION SINK-F)>

<ROUTINE SINK-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A small white sink, under siege: Mika's cleanser, toner, essence, serum, other serum, sunscreen, and a single bar of soap that belongs to you and is ashamed of itself." CR>)
          (<VERB? USE RUB TURN-IT OPEN>
           <TELL "You wash your hands and your face. In the mirror, the girl washes hers." CR>)>>

<OBJECT BATHTUB
    (IN BATHROOM)
    (DESC "bathtub")
    (SYNONYM BATHTUB TUB BATH OFURO)
    (ADJECTIVE DEEP SQUARE JAPANESE)
    (FLAGS NDESCBIT)
    (ACTION BATHTUB-F)>

<ROUTINE BATHTUB-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A deep, square tub, the kind you sit in up to your chin. Wash first, on the stool, then soak: Mika has explained this twice and drawn a diagram." CR>)
          (<VERB? ENTER USE SIT-ON TAKE FILL>
           <TELL "You wash on the little stool, then run the bath as hot as you can stand and sink into it up to your chin. ">
           <COND (<==? ,PERIOD 1>
                  <SETG RELIEF 40>
                  <TELL "The heat soaks into the ache low in your stomach and, very slowly, unknots it. You stay until your fingers wrinkle." CR>)
                 (T <TELL "Everything is warm, and quiet, and for twenty minutes nothing is complicated at all." CR>)>)>>

<OBJECT BATH-CABINET
    (IN BATHROOM)
    (DESC "bathroom cabinet")
    (SYNONYM CABINET CUPBOARD)
    (ADJECTIVE BATHROOM MIRRORED)
    (FLAGS NDESCBIT CONTBIT OPENABLEBIT SEARCHBIT)
    (CAPACITY 50)
    (ACTION BATH-CABINET-F)>

<ROUTINE BATH-CABINET-F ()
    <COND (<AND <VERB? EXAMINE> <NOT <FSET? ,BATH-CABINET ,OPENBIT>>>
           <TELL "A mirrored cabinet over the sink. It's shut." CR>)
          (<VERB? EXAMINE SEARCH>
           <TELL "Toothpaste, plasters, a hair dryer, four kinds of hair oil">
           <COND (<FIRST? ,BATH-CABINET> <TELL ", and " >  <PRINT-CONTENTS ,BATH-CABINET>)>
           <TELL "." CR>)>>

<ROOM MIKA-ROOM
    (IN ROOMS)
    (DESC "Mika's Room")
    (FLAGS LIGHTBIT)
    (WEST TO FLAT)
    (OUT TO FLAT)
    (ACTION MIKA-ROOM-F)>

<ROUTINE MIKA-ROOM-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Mika's room is the opposite of yours: a futon folded away with military neatness, a sewing machine on a low desk, a dressmaker's dummy wearing half a jacket, and a wall of fashion magazines in colour order. Pinned above the desk is a photo of the two of you as children, you in a cardboard crown, Mika in a tablecloth she had made into a ballgown. The main room is west." CR>)>>

<OBJECT SEWING-MACHINE
    (IN MIKA-ROOM)
    (DESC "sewing machine")
    (SYNONYM MACHINE DUMMY JACKET)
    (ADJECTIVE SEWING DRESSMAKER)
    (FLAGS NDESCBIT)
    (ACTION MIKA-STUFF-F)>

<OBJECT MAGAZINES
    (IN MIKA-ROOM)
    (DESC "magazines")
    (SYNONYM MAGAZINES MAGAZINE)
    (ADJECTIVE FASHION)
    (FLAGS NDESCBIT PLURALBIT)
    (ACTION MIKA-STUFF-F)>

<OBJECT PHOTO
    (IN MIKA-ROOM)
    (DESC "photo")
    (SYNONYM PHOTO PHOTOGRAPH PICTURE)
    (FLAGS NDESCBIT)
    (ACTION MIKA-STUFF-F)>

<ROUTINE MIKA-STUFF-F ()
    <COND (<VERB? EXAMINE READ>
           <COND (<==? ,PRSO ,PHOTO>
                  <TELL "You, aged six, in a cardboard crown, scowling; Mika, aged ten, in a tablecloth ballgown, radiant. Even then she was dressing people. Even then you let her." CR>)
                 (<==? ,PRSO ,MAGAZINES>
                  <TELL "Years of fashion magazines, in colour order: a rainbow of spines. Some pages are folded down. One is circled: SPRING LINE, PETAL BOUTIQUE." CR>)
                 (T <TELL "The dummy wears half a jacket in navy wool, pinned and chalked. The sewing machine has a sticky note on it: DO NOT TOUCH, KANA, I MEAN IT." CR>)>)
          (<VERB? TAKE PUSH USE>
           <TELL "Mika would kill you. Slowly. With pinking shears." CR>)>>

;"==========================================================================="
;" The first period: Wednesday and Thursday"
;"==========================================================================="

<GLOBAL PERIOD 0>      ;"0 not yet, 1 now, 2 over"
<GLOBAL PADS 8>        ;"pads in your packet"
<GLOBAL PILLS 0>       ;"painkillers"
<GLOBAL PROT 0>        ;"turns till you need to change"
<GLOBAL OVERDUE 0>     ;"turns since you needed to"
<GLOBAL RELIEF 0>      ;"turns of cramp relief left"
<GLOBAL CRAMP-T 0>
<GLOBAL YUI-PADS <>>
<GLOBAL LOO-ONCE <>>

<CONSTANT PERIOD-DAY 3>
<CONSTANT PAD-TURNS 40>

<OBJECT PERIOD-TOPIC
    (IN GLOBAL-OBJECTS)
    (DESC "periods")
    (SYNONYM PERIOD PERIODS CRAMPS CRAMP)
    (ADJECTIVE MY FIRST)
    (FLAGS NARTICLEBIT)
    (ACTION TOPIC-F)>

<OBJECT PAD-PACKET
    (IN BATH-CABINET)
    (DESC "packet of pads")
    (SYNONYM PADS PAD PACKET)
    (ADJECTIVE SANITARY)
    (FLAGS TAKEBIT)
    (GENERIC PADS-GENERIC)
    (ACTION PAD-PACKET-F)>

<ROUTINE PAD-PACKET-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A soft plastic packet of pads. ">
           <COND (<0? ,PADS> <TELL "It's empty. Kusuri-ya sells more, and so does SunnyMart." CR>)
                 (T <TELL N ,PADS " left." CR>)>)
          (<VERB? USE WEAR> <CHANGE-PAD>)>>

<OBJECT SHOP-PADS
    (IN LOCAL-GLOBALS)
    (DESC "pads on the shelf")
    (SYNONYM PADS PAD PACKET PACKETS)
    (ADJECTIVE SANITARY SHELF)
    (FLAGS NDESCBIT NARTICLEBIT)
    (GENERIC PADS-GENERIC)
    (ACTION SHOP-PADS-F)>

<ROUTINE PADS-GENERIC (TBL "AUX" (MAX <GETB .TBL 0>) O BUYING)
    <SET BUYING <EQUAL? ,P-V-WORD ,W?BUY ,W?PURCHASE>>
    <DO (I 1 .MAX) (END <RFALSE>)
        <SET O <GET/B .TBL .I>>
        <COND (.BUYING <COND (<EQUAL? .O ,SHOP-PADS ,SHOP-PILLS> <RETURN .O>)>)
              (<NOT <EQUAL? .O ,SHOP-PADS ,SHOP-PILLS>> <RETURN .O>)>>>

<ROUTINE SHOP-PADS-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A shelf of pads, in more sizes and shapes than seems strictly necessary. A packet of eight is 400 yen." CR>)
          (<VERB? TAKE> <TELL "You'd have to BUY a packet." CR>)
          (<VERB? BUY>
           <COND (<NOT <OR <AND <==? ,HERE ,PHARMACY> <IN? ,SATO ,HERE>>
                           <AND <==? ,HERE ,SUNNYMART> <IN? ,TANAKA ,HERE>>>>
                  <TELL "There's nobody at the till." CR>)
                 (<L? ,YEN 4> <TELL "They're 400 yen, and you haven't got it." CR>)
                 (T
                  <SETG YEN <- ,YEN 4>>
                  <SETG PADS <+ ,PADS 8>>
                  <MOVE ,PAD-PACKET ,PLAYER>
                  <COND (<==? ,HERE ,PHARMACY>
                         <TELL "Mrs. Sato puts the packet in a paper bag, folds the top over twice, and hands it to you without a flicker. \"Painkillers before it gets bad, dear, not after.\"">)
                        (T <TELL "Mr. Tanaka rings them up with exactly the same cheerful face he uses for onigiri, which you appreciate more than you can say.">)>
                  <TELL " (You have " N ,PADS " pads now, and ">
                  <PRINT-YEN ,YEN>
                  <TELL ".)" CR>)>)>>

<OBJECT PILL-STRIP
    (DESC "strip of painkillers")
    (SYNONYM PAINKILLER PILLS PILL STRIP TABLETS)
    (FLAGS TAKEBIT)
    (GENERIC PADS-GENERIC)
    (ACTION PILLS-F)>

<ROUTINE PILLS-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A foil strip of painkillers. " N ,PILLS " left. One at a time, with water, and not on an empty stomach." CR>)
          (<AND <VERB? TAKE EAT USE> <IN? ,PILL-STRIP ,PLAYER>>
           <COND (<0? ,PILLS> <TELL "The strip is empty." CR>)
                 (T
                  <SETG PILLS <- ,PILLS 1>>
                  <SETG RELIEF 60>
                  <TELL "You take a painkiller, with water. ">
                  <COND (<==? ,PERIOD 1> <TELL "Twenty minutes later the fist inside you lets go, finger by finger.">)
                        (T <TELL "It doesn't do much, because nothing hurts.">)>
                  <TELL " (" N ,PILLS " left.)" CR>)>)>>

<OBJECT SHOP-PILLS
    (IN PHARMACY)
    (DESC "painkillers on the counter")
    (SYNONYM PAINKILLER PILLS TABLETS)
    (FLAGS NDESCBIT NARTICLEBIT)
    (GENERIC PADS-GENERIC)
    (ACTION SHOP-PILLS-F)>

<ROUTINE SHOP-PILLS-F ()
    <COND (<VERB? EXAMINE> <TELL "Painkillers, six to a strip, 600 yen." CR>)
          (<VERB? TAKE> <TELL "You'd have to BUY them." CR>)
          (<VERB? BUY>
           <COND (<NOT <IN? ,SATO ,HERE>> <TELL "There's nobody at the till." CR>)
                 (<L? ,YEN 6> <TELL "They're 600 yen, and you haven't got it." CR>)
                 (T
                  <SETG YEN <- ,YEN 6>>
                  <SETG PILLS <+ ,PILLS 6>>
                  <MOVE ,PILL-STRIP ,PLAYER>
                  <TELL "\"One at a time, with water, and eat something first,\" says Mrs. Sato, and makes you say it back to her. (You have " N ,PILLS " painkillers now.)" CR>)>)>>

<OBJECT HOT-BOTTLE
    (DESC "hot-water bottle")
    (SYNONYM BOTTLE COVER)
    (ADJECTIVE HOT WATER HOT-WATER BEAR)
    (FLAGS TAKEBIT)
    (ACTION HOT-BOTTLE-F)>

<ROUTINE HOT-BOTTLE-F ()
    <COND (<VERB? EXAMINE>
           <TELL "An old rubber hot-water bottle in a knitted bear cover, missing one ear. It was yours when you were six and had chickenpox. Mika kept it." CR>)
          (<VERB? USE FILL HUG>
           <COND (<NOT <EQUAL? ,HERE ,FLAT ,YOUR-ROOM ,MIKA-ROOM ,BATHROOM>>
                  <TELL "The hot-water bottle needs a kettle and a sofa. Home." CR>)
                 (T
                  <SETG RELIEF 40>
                  <TELL "You fill the bear from the kettle, curl up round it, and hold it against your stomach. ">
                  <COND (<==? ,PERIOD 1> <TELL "The heat seeps into the ache and loosens it, the way it did when you were six." CR>)
                        (T <TELL "It's lovely, even though nothing hurts." CR>)>)>)>>

<SYNTAX HUG OBJECT = V-HUG>
<VERB-SYNONYM HUG CUDDLE HOLD>
<ROUTINE V-HUG ()
    <COND (<FSET? ,PRSO ,PERSONBIT> <TELL D ,PRSO " looks startled, then pats you on the back." CR>)
          (T <TELL "You hug " T ,PRSO ". It doesn't hug back." CR>)>>

<SYNTAX CHANGE OBJECT = V-CHANGE>
<SYNTAX CHANGE = V-CHANGE>
<ROUTINE V-CHANGE ()
    <COND (<AND ,PRSO <FSET? ,PRSO ,WEARBIT>> <TELL "Just WEAR what you want to change into." CR>)
          (T <CHANGE-PAD>)>>

<SYNTAX PEE = V-PEE>
<VERB-SYNONYM PEE WEE>
<ROUTINE V-PEE () <USE-LOO>>

<ROUTINE LOO-HERE? ()
    <EQUAL? ,HERE ,BATHROOM ,LADIES ,MAID-CAFE ,ARCADE ,SUNNYMART ,PETAL>>

<ROUTINE USE-LOO ()
    <COND (<NOT <LOO-HERE?>>
           <TELL "There's no toilet here. ">
           <COND (<EQUAL? ,HERE ,FLAT ,YOUR-ROOM ,MIKA-ROOM> <TELL "The bathroom's off the main room, to the west." CR>)
                 (<==? ,HERE ,TOILETS> <TELL "The ladies' is east." CR>)
                 (<EQUAL? ,HERE ,CAMPUS ,LECTURE-HALL ,CHEM-LAB> <TELL "The ladies' is south of the main corridor, then east." CR>)
                 (T <TELL "Home, or the ladies' on campus, or one of the shops and cafes." CR>)>)
          (T
           <TELL "You use the loo, ">
           <COND (,LOO-ONCE <TELL "sitting down; you're getting used to it.">)
                 (T <SETG LOO-ONCE T> <TELL "sitting down, which is new, and turns out to be fine.">)>
           <CRLF>
           <COND (<==? ,PERIOD 1> <CHANGE-PAD>)>)>
    <RTRUE>>

<ROUTINE CHANGE-PAD ()
    <COND (<N==? ,PERIOD 1> <TELL "There's nothing to change." CR>)
          (<NOT <LOO-HERE?>> <TELL "Not here! Find a toilet." CR>)
          (<AND <IN? ,PAD-PACKET ,PLAYER> <G? ,PADS 0>>
           <SETG PADS <- ,PADS 1>>
           <SETG PROT ,PAD-TURNS>
           <SETG OVERDUE 0>
           <TELL "You change your pad: peel, fold, wrap, bin, new one, wings. Mika's way. (" N ,PADS " left.)" CR>)
          (T
           <SETG PROT 15>
           <SETG OVERDUE 0>
           <TELL "You've nothing to change into. You fold up a thick wad of toilet paper, as every girl in history has done at least once, and make a note to buy pads. (Kusuri-ya, or SunnyMart.)" CR>)>>

<ROUTINE LIGHT-BOTTOM? ()
    <OR <WORN? ,SUNDRESS> <WORN? ,PLEATED> <WORN? ,GOWN>>>

;"Called every turn from I-CLOCK"
<ROUTINE PERIOD-TICK ()
    <COND (<N==? ,PERIOD 1> <RFALSE>)>
    <COND (<G? ,PROT 0>
           <SETG PROT <- ,PROT 1>>
           <COND (<0? ,PROT>
                  <CRLF>
                  <TELL "(It's been a few hours. You need to change: find a toilet.)" CR>)>)
          (T
           <SETG OVERDUE <+ ,OVERDUE 1>>
           <COND (<==? ,OVERDUE 15>
                  <CRLF>
                  <COND (<WORN? ,PERIOD-KNICKERS>
                         <TELL "You realise you're overdue a change, and that the period knickers have been quietly doing their job. You love them. You'd marry them." CR>)
                        (<LIGHT-BOTTOM?>
                         <TELL "You feel it before you see it: warm, and then cold, and then the sinking feeling. You check. It's there, a small dark stain on the back of your " D <OR <WORN-IN-SLOT ,SL-DRESS> <WORN-IN-SLOT ,SL-BOTTOM>> ". Dark bottoms, Mika said. Of course she did. You hold your bag behind you and walk very carefully. It happens to everyone, Mika said. EVERYONE. (Find a toilet, and change.)" CR>)
                        (T
                         <TELL "A warm, sinking moment. You check, and... it's on your knickers, but your clothes are dark enough. Phew. Find a toilet." CR>)>)>)>
    <COND (<G? ,RELIEF 0> <SETG RELIEF <- ,RELIEF 1>>)
          (T
           <SETG CRAMP-T <+ ,CRAMP-T 1>>
           <COND (<0? <MOD ,CRAMP-T 20>>
                  <CRLF>
                  <COND (<0? <MOD ,CRAMP-T 40>>
                         <TELL "The ache low in your stomach wrings itself out like a dishcloth, again. You stop, and breathe, and wait for it to pass." CR>)
                        (T
                         <TELL "A cramp, like a fist closing inside you. You fold over for a moment. (A painkiller, a hot-water bottle, or a hot bath would help.)" CR>)>)>)>>

;"Called from NEW-DAY"
<ROUTINE PERIOD-MORNING ()
    <COND (<==? ,DAY ,PERIOD-DAY>
           <SETG PERIOD 1>
           <TELL "You wake up with a dull ache low in your stomach, as though someone is wringing it out like a dishcloth, and a sticky, sinking feeling, and you look, and." CR CR "Oh." CR CR "OH." CR CR>
           <TELL "Mika is at your door before you've finished shouting. She takes one look and goes into Big Sister Mode, which you have never seen before: calm, quick and enormously kind." CR CR>
           <TELL "Pads from the bathroom cabinet, and how they go. A painkiller, with toast first. The old hot-water bottle with the bear cover. Change it every few hours. Dark bottoms for a few days, unless you like living dangerously. \"And if it goes wrong,\" she says, \"it goes wrong, and you tie a jacket round your waist, and it happens to everyone. Everyone.\"" CR CR>
           <TELL "Then she makes you hot chocolate, at seven in the morning, and sits on the end of your bed, and says, \"Welcome to the club,\" and you don't know whether to laugh or cry, so you do both." CR CR>
           <TELL "(Mika has given you a packet of pads, two painkillers, and the hot-water bottle, and you're wearing a pad. Use a toilet to change every few hours. The cramps will last today and tomorrow.)" CR CR>
           <MOVE ,PAD-PACKET ,PLAYER>
           <SETG PADS <- ,PADS 1>>
           <SETG PILLS 2>
           <MOVE ,PILL-STRIP ,PLAYER>
           <MOVE ,HOT-BOTTLE ,PLAYER>
           <SETG PROT ,PAD-TURNS>
           <SETG RELIEF 10>)
          (<==? ,DAY <+ ,PERIOD-DAY 1>>
           <SETG PROT 0>
           <SETG OVERDUE 0>
           <TELL "Day two. The ache is waiting for you when you wake up, and it's worse, and the first thing you do is change. Mika, without a word, puts a hot chocolate and a painkiller by your bed and goes back to bed herself." CR CR>
           <COND (<L? ,PILLS 2> <SETG PILLS <+ ,PILLS 1>> <MOVE ,PILL-STRIP ,PLAYER>)>
           <SETG PADS <- ,PADS 1>>
           <COND (<L? ,PADS 0> <SETG PADS 0>)>
           <SETG PROT ,PAD-TURNS>)
          (<==? ,DAY <+ ,PERIOD-DAY 2>>
           <SETG PERIOD 2>
           <SETG SCORE <+ ,SCORE 5>>
           <TELL "It's over, for this month. You feel about twenty kilos lighter, and absurdly proud of yourself." CR CR>)>>

<ROUTINE PERIOD-TALK (WHO)
    <COND (<==? .WHO ,MIKA>
           <COND (<==? ,PERIOD 0>
                  <TELL "\"When it comes, you'll know,\" says Mika. \"Pads are in the bathroom cabinet, Kusuri-ya sells more, and painkillers are your friend. And chocolate. Mostly chocolate.\"" CR>)
                 (<==? ,PERIOD 1>
                  <TELL "\"Change every few hours, painkiller BEFORE it gets bad, hot-water bottle, bath, dark bottoms,\" Mika counts off on her fingers. \"And chocolate. And if anyone at uni asks why you're grumpy, you say 'cramps' and watch every man in the room leave.\"" CR>)
                 (T <TELL "\"You survived your first one,\" says Mika. \"Only four hundred more to go. I'm KIDDING. Mostly.\"" CR>)>)
          (<==? .WHO ,SATO>
           <TELL "\"First one? Pads to start: easy, and you can see how it's going. Painkillers before it gets bad, not after. And a hot-water bottle. Tea. Rest. No one should be brave about it, dear.\"" CR>)
          (<==? .WHO ,YUI>
           <COND (<AND <==? ,PERIOD 1> <NOT ,YUI-PADS>>
                  <SETG YUI-PADS T>
                  <SETG PADS <+ ,PADS 3>>
                  <MOVE ,PAD-PACKET ,PLAYER>
                  <TELL "Yui doesn't say a word. She just unzips the inside pocket of her bag and slides three pads across to you under the desk, as smoothly as passing a note. \"Always carry spares,\" she whispers. \"Somebody did that for me once.\" (You have " N ,PADS " pads.)" CR>)
                 (T <TELL "\"Hot-water bottle,\" says Yui seriously, \"and a sad film, and you're allowed to cry at the sad film. That's the rule.\"" CR>)>)
          (<==? .WHO ,KENJI>
           <TELL "Kenji goes red to the ears. \"I, uh. My sister says chocolate,\" he says. \"I can get you chocolate. Do you want chocolate? I'm going to get you chocolate.\"" CR>)
          (<==? .WHO ,KURODA>
           <TELL "\"Prostaglandins,\" says Professor Kuroda, without looking up. \"Ibuprofen inhibits their synthesis. Take it with food. Go away.\" It's the kindest thing he has ever said to you." CR>)
          (<==? .WHO ,CHOUCHOU>
           <TELL "\"Oh, HONEY.\" Chouchou steers you to a chair by the radiator and brings you a heat pack and a cocoa with a heart on it. \"On the house. Sparkle tomorrow.\"" CR>
           <SETG RELIEF 30>)
          (<==? .WHO ,KANZAKI>
           <TELL "\"Black,\" says Ms. Kanzaki. \"This week, you wear black. That is not fashion advice. That is wisdom.\"" CR>)
          (T <TELL D .WHO " looks embarrassed and changes the subject." CR>)>>

<OBJECT PERIOD-KNICKERS
    (IN PHARMACY)
    (DESC "pair of period knickers")
    (SYNONYM KNICKERS PANTS UNDERWEAR)
    (ADJECTIVE PERIOD BLACK SENSIBLE)
    (FLAGS WEARBIT TAKEBIT)
    (SLOT 4) (LOOK 0) (PRICE 15)
    (GDESC "Period knickers. The big black sensible ones, with a lining that apparently holds a whole teacup. You'd never have believed it.")
    (ACTION GARMENT-F)>

;"==========================================================================="
;" Midnight, and the end"
;"==========================================================================="

<ROUTINE MIDNIGHT-SCENE ()
    <COND (<NOT <IN? ,BLUE-CAPSULE ,PLAYER>>
           <COND (<IN? ,BLUE-CAPSULE ,DRESSER> <MOVE ,BLUE-CAPSULE ,PLAYER>)>)>
    <COND (<IN? ,BLUE-CAPSULE ,PLAYER>
           <SETG MIDNIGHT T>
           <FSET ,DRESSER ,OPENBIT>
           <TELL "MIDNIGHT" CR CR>
           <TELL "The moon is full over Sakuragaoka. In your room, in your pyjamas, you hold the blue capsule up to the window, and it glows." CR CR>
           <TELL "Who will you be in the morning? SWALLOW the capsule, and be Kenta again; or PUT it in the DRESSER, and stay Kana." CR>)
          (T <THE-END 0>)>>

<ROUTINE CHOOSE-BOY ()
    <REMOVE ,BLUE-CAPSULE>
    <THE-END 1>>

<ROUTINE CHOOSE-GIRL ()
    <MOVE ,BLUE-CAPSULE ,DRESSER>
    <THE-END 2>>

;"CHOICE: 0 never had it, 1 back to Kenta, 2 staying Kana"
<ROUTINE THE-END (CHOICE)
    <CRLF>
    <COND (<==? .CHOICE 1>
           <TELL "You think about the dresser, and the ladies' room, and the lanterns. You think about who you were, and who you've been for three weeks, and who you'd like to be on Monday." CR CR>
           <TELL "You swallow it. It tastes of blue, somehow, and of rain." CR CR>
           <TELL "You wake up at seven with your old voice and your old hands and your old, terrible hair. You lie there for a while, being Kenta. It's fine. It's good. It's strange. You find a petal in your hair, and keep it." CR>)
          (<==? .CHOICE 2>
           <TELL "You think about who you were. You think about the dresser, and the ladies' room, and the lanterns, and the girl in the mirror, who has started, at some point, to look like you." CR CR>
           <TELL "You put the capsule in the back of the dresser drawer. At midnight it stops glowing. In the morning, it's just a sweet, and you're still Kana, and you find that you're smiling." CR>)
          (T
           <TELL "MIDNIGHT" CR CR>
           <TELL "The moon is full over Sakuragaoka. Somewhere, in an alley, in the rain that isn't falling, a machine you never found again switches off its light." CR CR>
           <TELL "By morning it's too late, and you're Kana, for good. You knew it would be, more or less. You lie in bed, listening to Mika singing in the kitchen, and wait to feel sad about it." CR>)>
    <CRLF>
    <TELL "WHAT BECAME OF EVERYONE" CR CR>
    <COND (<==? ,ANSWER 3>
           <COND (<==? ,ANSWERER ,KENJI>
                  <COND (<==? .CHOICE 1>
                         <TELL "Kenji is waiting outside the flat on Monday morning. He looks at Kenta, and Kenta looks at him. \"So,\" he says. \"Still yes,\" he says, before you can ask. \"Obviously. It was always you, idiot.\" Raid Night is Thursdays. So, now, are dates." CR CR>)
                        (T
                         <TELL "Kenji and Kana are the worst-kept secret in the chemistry department. They hold hands under the lab bench. Raid Night is Thursdays. So are dates. Kuroda pretends not to see." CR CR>)>)
                 (T
                  <COND (<==? .CHOICE 1>
                         <TELL "Yui meets Kenta at Cafe Momo on Monday. She looks at him for a long time across the pudding, and then says, \"You look like the boy who lent me pens,\" and takes his hand. She doesn't let go." CR CR>)
                        (T
                         <TELL "Yui and Kana read on the riverbank on Sundays, under one umbrella when it rains. Yui tells her friends about her girlfriend at last." CR CR>)>)>)>
    <COND (<==? .CHOICE 1>
           <TELL "Mika cries for a whole morning, and then gets over it, and then gives every one of her old clothes to Second Chance except the sundress, which she keeps \"in case\". She still calls you \"little sister\" when she wants something." CR>)
          (T
           <TELL "Mika is unbearable for a month. She buys you a dresser of your own. She tells your parents, on a video call, with a slideshow. They take it better than anyone expected, which Mika takes credit for." CR>)>
    <COND (<AND <OR <G=? ,KENJI-LOVE 4> ,KENJI-TOLD>
                <NOT <AND <==? ,ANSWER 3> <==? ,ANSWERER ,KENJI>>>>
           <TELL CR "Kenji is still your best friend: the healer to your tank, every Thursday, whoever you are." CR>)>
    <COND (<AND <OR <G=? ,YUI-LOVE 4> ,YUI-TOLD>
                <NOT <AND <==? ,ANSWER 3> <==? ,ANSWERER ,YUI>>>>
           <TELL CR "Yui is your best friend now: books, pudding, and long talks about nothing." CR>)>
    <COND (,ESSAY-HANDED
           <TELL CR "Kenta's essay on Rome gets the highest mark in the year. Dr. Ishida reads the last sentence aloud to the next year's students, and doesn't say who wrote it." CR>)>
    <COND (,POEMS-RETURNED
           <TELL CR "The book of poems goes back to the library at last, with Yui's note still in it. Professor the cat sleeps on it for a week." CR>)>
    <COND (,SATO-TOLD
           <TELL CR "Every April, Mrs. Sato leaves a sprig of cherry blossom by the stone tanuki at the corner of Sakura Heights, for Haruko. This year there are two." CR>)>
    <COND (,HIRED
           <TELL CR "You keep the job at SunnyMart. Mr. Tanaka makes you shift leader by summer." CR>)>
    <COND (,GOT-GRANT
           <TELL CR "Professor Kuroda never publishes the paper. But there's a thick folder in his bottom drawer labelled TANUKI, full of everything you told him, and the printout with the leaf on it is framed over his desk. He still checks the forecast every time it rains." CR>)
          (<G=? ,CURE 2>
           <TELL CR "Professor Kuroda never publishes the paper. He does keep the printout with the leaf on it, framed, over his desk." CR>)>
    <CRLF>
    <TELL "    *** THE END: ">
    <COND (<AND <==? ,ANSWER 3> <==? .CHOICE 1>> <TELL "LOVE, RETURNED">)
          (<AND <==? ,ANSWER 3> <==? .CHOICE 2>> <TELL "LOVE, AS YOU ARE">)
          (<==? ,ANSWER 3> <TELL "LOVE, UNDER THE LANTERNS">)
          (<AND <==? ,ANSWER 2> <N==? .CHOICE 0>> <TELL "FRIENDS IN ANY BODY">)
          (<==? .CHOICE 1> <TELL "BACK TO SQUARE ONE (BUT ROUNDER)">)
          (<==? .CHOICE 2> <TELL "HAND-ME-DOWNS, ALL MINE NOW">)
          (T <TELL "THE MACHINE IN THE RAIN">)>
    <TELL " ***" CR CR>
    <V-SCORE>
    <QUIT>>
