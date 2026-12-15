<VERSION XZIP>
<CONSTANT RELEASEID 1>
<SETG USE-SCORING? T>
<INSERT-FILE "parser">

<CONSTANT GAME-BANNER
"HAND-ME-DOWNS|
A nerd, a gacha machine, and a big sister who always wanted a little one.|
A ZIL adaptation of the tile RPG. Type HELP for help.">

;"Points: first proper outfit 5, the ladies' 5, the truth to a friend 5,
  capsule to Kuroda 5, the analysis 5, the legend 5, the research grant 5,
  first shift 5, the blue capsule 10, a yes under the lanterns 10"
<CONSTANT MAX-SCORE 60>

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

<ROUTINE RAINY? ()
    <EQUAL? ,DAY 3 5 6>>

<ROUTINE OUTDOORS? ()
    <EQUAL? ,HERE ,HEIGHTS ,ALLEY ,MAIN-STREET ,LOWER-STREET ,PARK>>

;"Prints a sum kept in hundreds as yen, with a thousands comma"
<ROUTINE PRINT-YEN (HUNDREDS "AUX" THOU REST)
    <SET REST <MOD .HUNDREDS 10>>
    <SET THOU </ .HUNDREDS 10>>
    <COND (<0? .HUNDREDS> <TELL "no money at all">)
          (<0? .THOU> <TELL N .REST "00 yen">)
          (T <TELL N .THOU "," N .REST "00 yen">)>>

;"==========================================================================="
;" Verbs"
;"==========================================================================="

<SYNTAX TALK TO OBJECT (FIND PERSONBIT) = V-TALK-TO>
<SYNTAX TALK WITH OBJECT (FIND PERSONBIT) = V-TALK-TO>
<VERB-SYNONYM TALK CHAT SPEAK>
<SYNTAX GREET OBJECT (FIND PERSONBIT) = V-TALK-TO>
<SYNTAX HELLO OBJECT (FIND PERSONBIT) = V-TALK-TO>
<VERB-SYNONYM HELLO HI>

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

<ROUTINE V-TURN-IT ()
    <TELL "Nothing happens." CR>>

<ROUTINE V-HELP ()
    <TELL "Sakuragaoka, a university town, the last week of April. A week ago, walking home at two in the morning in the rain, you bought a pink sweet from a capsule machine that had never been in that alley before, and you woke up a girl. Your big sister Mika took it very well." CR CR>
    <TELL "By midnight on Sunday, under the full moon, you must decide which of you to be. To have a choice at all, you'll need the cure." CR CR>
    <TELL "Useful commands: TALK TO someone, ASK someone ABOUT something, TELL someone ABOUT something (THE TRUTH, for instance), GIVE, BUY, WEAR, WORK, SLEEP, WAIT FOR EVENING (or NIGHT), CONFESS TO someone, and DIARY, which tells you the day, your money and what you know. You can only change clothes at home or in a shop's fitting room." CR>>

;"==========================================================================="
;" Time"
;"==========================================================================="

<ROUTINE GO ()
    <CRLF>
    <TELL "Sakuragaoka, a university town, April. You're a first-year at Sakuragaoka University, living in your big sister Mika's flat while your parents work abroad, and you are very good at exactly one nerdy thing: you are the best healer in Starfall Online, and your best friend Kenji has the screenshots to prove it." CR CR>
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

<ROUTINE I-CLOCK ()
    <COND (<AND <RAINY?> <OUTDOORS?> <NOT ,SOAKED> <NOT <IN? ,UMBRELLA ,PLAYER>>>
           <SETG SOAKED T>
           <CRLF>
           <TELL "The rain finds you in a few steps: down your collar, into your shoes, through everything you're wearing. You are soaked." CR>)>
    <COND (<==? ,PHASE ,PH-MORNING> <RFALSE>)>
    <SETG PHASE-TURNS <+ ,PHASE-TURNS 1>>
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
    <RFALSE>>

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
          (<==? ,PHASE ,PH-DAY> <REMOVE ,MIKA>)
          (T <MOVE ,MIKA ,FLAT>)>
    ;"Kenji and Yui: lectures on weekdays, the park on Saturday, Sakura Night on Sunday"
    <COND (<AND <==? ,PHASE ,PH-DAY> .WEEKDAY>
           <MOVE ,KENJI ,LECTURE-HALL> <MOVE ,YUI ,LECTURE-HALL>)
          (<AND <==? ,PHASE ,PH-DAY> <==? ,DAY 6>>
           <MOVE ,KENJI ,PARK> <MOVE ,YUI ,PARK>)
          (<AND <==? ,DAY 7> <G=? ,PHASE ,PH-EVENING>>
           <MOVE ,KENJI ,PARK> <MOVE ,YUI ,PARK>)
          (T <REMOVE ,KENJI> <REMOVE ,YUI>)>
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
    <COND (<RAINY?>
           <TELL "Rain drums on the window. Down in the street, umbrellas bob past like jellyfish." CR CR>)
          (<==? ,DAY 7>
           <TELL "The sky is clear and blue, and there are petals on your windowsill. Tonight is Sakura Night, and at midnight the moon is full." CR CR>)
          (T
           <TELL "Sunlight through the curtains, and the smell of Mika burning toast." CR CR>)>
    <PLACE-PEOPLE>
    <V-LOOK>>

<ROUTINE V-SLEEP ()
    <COND (<N==? ,HERE ,YOUR-ROOM>
           <TELL "Not here. Your bed's at home." CR>)
          (<L? ,PHASE ,PH-EVENING>
           <TELL "It's the middle of the day. Mika would drag you out of bed by your ankles." CR>)
          (<==? ,DAY 7>
           <COND (,MIDNIGHT <CHOOSE-GIRL>)
                 (T <MIDNIGHT-SCENE>)>)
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
    <COND (<L=? ,DAY 3> <TELL "Wednesday, Friday and Saturday">)
          (<L=? ,DAY 5> <TELL "Friday and Saturday">)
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
    <LTABLE TEE HOODIE JEANS BLOUSE PLEATED LONG-SKIRT SUNDRESS LBD BUNNY-TEE GOWN>>

;"A plain number: ZILF's DO takes a form as its end bound to be an exit test"
<CONSTANT NGARMENTS 10>

<ROUTINE CHANGING-OK? ()
    <EQUAL? ,HERE ,YOUR-ROOM ,SECOND-CHANCE ,LADIES>>

<ROUTINE WORN? (G)
    <AND <IN? .G ,PLAYER> <FSET? .G ,WORNBIT>>>

<ROUTINE WORN-IN-SLOT (S "AUX" G)
    <DO (I 1 ,NGARMENTS) (END <RFALSE>)
        <SET G <GET ,GARMENTS .I>>
        <COND (<AND <WORN? .G> <==? <GETP .G ,P?SLOT> .S>> <RETURN .G>)>>>

<ROUTINE DRESSED? ()
    <OR <WORN-IN-SLOT ,SL-DRESS>
        <AND <WORN-IN-SLOT ,SL-TOP> <WORN-IN-SLOT ,SL-BOTTOM>>>>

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
               <COND (<OR <==? .S ,SL-DRESS> <==? .WS ,SL-DRESS> <==? .WS .S>>
                      <COND (<NOT .OFF> <TELL "You take off " T .W>)
                            (T <TELL " and " T .W>)>
                      <SET OFF T>
                      <STASH .W>)>)>>
    <COND (.OFF <TELL ", and put on " T .G "." CR>)
          (T <TELL "You put on " T .G "." CR>)>
    <MOVE .G ,PLAYER>
    <FSET .G ,WORNBIT>
    <COND (<DRESSED?>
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
                  <TELL "Not here! You can change at home, or in Second Chance's fitting room." CR>)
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
           <COND (<NOT <OR <AND <==? ,HERE ,SUNNYMART> <IN? ,TANAKA ,HERE>>
                           <AND <==? ,HERE ,SECOND-CHANCE> <IN? ,GORO ,HERE>>>>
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

;"==========================================================================="
;" Home: your room"
;"==========================================================================="

<ROOM YOUR-ROOM
    (IN ROOMS)
    (DESC "Your Room")
    (FLAGS LIGHTBIT)
    (SOUTH TO FLAT)
    (OUT TO FLAT)
    (ACTION YOUR-ROOM-F)>

<ROUTINE YOUR-ROOM-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Your room in Mika's flat: a futon-sized bed, a desk buried in energy-drink cans and a gaming laptop with a Starfall Online sticker, and, against the wall, a white dresser with a long mirror beside it that Mika carried in on the first morning. The dresser used to hold three T-shirts. It doesn't any more. The door to the rest of the flat is south." CR>)>>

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
    (FLAGS NDESCBIT CONTBIT OPENBIT SEARCHBIT)
    (CAPACITY 100)
    (ACTION DRESSER-F)>

<ROUTINE DRESSER-F ()
    <COND (<VERB? EXAMINE SEARCH>
           <TELL "Half of Mika's wardrobe and all of yours, which isn't much. In it: ">
           <COND (<FIRST? ,DRESSER> <PRINT-CONTENTS ,DRESSER>)
                 (T <TELL "nothing at all">)>
           <TELL ". (You can WEAR anything here.)" CR>)
          (<VERB? CLOSE> <TELL "The drawers won't shut any more. There's too much in them." CR>)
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
    (IN YOUR-ROOM)
    (DESC "mirror")
    (SYNONYM MIRROR REFLECTION GIRL)
    (ADJECTIVE LONG)
    (FLAGS NDESCBIT)
    (ACTION MIRROR-F)>

<ROUTINE MIRROR-F ()
    <COND (<VERB? EXAMINE SEARCH>
           <DESCRIBE-ME>)>>

<ROUTINE DESCRIBE-ME ()
    <TELL "A girl of about nineteen, smallish, with ">
    <PRINT <GET ,HAIRS ,HAIR>>
    <TELL " hair to her shoulders and your eyes, exactly your eyes, looking back out of a face you're still getting used to. Kana, Mika calls you: it was the nearest name to Kenta she could think of at seven in the morning." CR>
    <TELL "You're wearing: ">
    <COND (<WORN? ,PYJAMAS> <TELL "pyjamas.">)
          (T <DESCRIBE-LOOK>)>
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
           <TELL "Your laptop, open on the Starfall Online login screen. Your character, a healer called Moonlit, is level 80. In the last week you've logged in once, and the girl's voice that said \"heal incoming\" over voice chat made Kenji go quiet for a full minute.">
           <COND (<IN? ,PINK-CAPSULE ,DESK> <TELL " Next to the laptop sits the empty pink capsule.">)>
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

;"==========================================================================="
;" Home: Mika's flat"
;"==========================================================================="

<ROOM FLAT
    (IN ROOMS)
    (DESC "Mika's Flat")
    (FLAGS LIGHTBIT)
    (NORTH TO YOUR-ROOM)
    (SOUTH PER LEAVE-FLAT)
    (OUT PER LEAVE-FLAT)
    (ACTION FLAT-F)>

<ROUTINE FLAT-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The main room of Mika's flat: a kitchenette, a low table with two cushions, a fridge covered in magnets, and a clothes rail of Mika's that has been slowly migrating towards your room all week. Your room is north. The front door is south." CR>)
          (<AND <==? .RARG ,M-ENTER> <IN? ,MIKA ,FLAT>>
           <MIKA-GREETS>)>>

<ROUTINE LEAVE-FLAT ()
    <COND (<WORN? ,PYJAMAS>
           <TELL "Mika plants herself in the doorway. \"You are NOT going out in your pyjamas. Dresser. Now.\"" CR>
           <RFALSE>)
          (<NOT <DRESSED?>>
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
           <TELL "Mika is at the table with toast and a plan. \"Right,\" she says. \"Cover story. You're Kana, my cousin from Sendai, staying a while. Kenta has gone home to the countryside with a terrible flu. Nobody will ever check. Nobody ever checks.\" She points her toast at you. \"And if anyone asks where your brother went, cough.\"" CR>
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

<ROUTINE MIKA-F ()
    <COND (<==? ,WINNER ,MIKA>
           <TELL "\"I'm your big sister, not your maid,\" says Mika. (Try TALK TO, ASK ABOUT, TELL ABOUT.)" CR>)
          (<VERB? EXAMINE>
           <TELL "Your big sister Mika: twenty-three, works at Petal Boutique, fashionable to the point of danger. She has always, always wanted a little sister, and is enjoying this far more than is decent." CR>)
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
          (<VERB? ASK-ABOUT TELL-ABOUT>
           <COND (<==? ,PRSI ,TRUTH> <TELL "\"I already know, silly,\" says Mika. \"I was there. I screamed.\"" CR>)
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
    <COND (<RAINY?>
           <COND (<==? ,PHASE ,PH-NIGHT> <TELL " Rain pours through the streetlights, and the gutters run like rivers.">)
                 (T <TELL " Rain is falling, steady and grey, and the petals are plastered to the pavement.">)>)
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
    <COND (<==? ,WINNER ,PON> <TELL "\"Hm hm hm,\" says the old man." CR>)
          (<VERB? EXAMINE>
           <TELL "A very small old man in a very large hat, sitting on a crate. He has a striped tail, and a leaf tucked in his hatband." CR>)
          (<VERB? TALK-TO ASK-ABOUT TELL-ABOUT>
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
    (ACTION CAMPUS-F)>

<ROUTINE CAMPUS-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The main corridor of the old arts building, all scuffed lino and noticeboards. The lecture hall is north, the chemistry lab west, and the gates back to the street east. Halfway along are two doors you used to walk past without thinking: the GENTS and the LADIES." CR>)>>

<ROUTINE TO-LECTURES ()
    <COND (<AND <==? ,PHASE ,PH-DAY> <L=? ,DAY 5>> ,LECTURE-HALL)
          (T <TELL "The lecture hall is locked. No lectures now." CR> <RFALSE>)>>

<ROUTINE TO-LAB ()
    <COND (<AND <==? ,PHASE ,PH-DAY> <L=? ,DAY 5>> ,CHEM-LAB)
          (T <TELL "The chemistry lab is locked. A note on the door in neat capitals: BACK MONDAY TO FRIDAY. DO NOT TOUCH ANYTHING. - K." CR> <RFALSE>)>>

<OBJECT GENTS
    (IN CAMPUS)
    (DESC "gents'")
    (SYNONYM GENTS MENS TOILET LOO)
    (ADJECTIVE MENS GENTS)
    (FLAGS NDESCBIT NARTICLEBIT)
    (ACTION GENTS-F)>

<ROUTINE GENTS-F ()
    <COND (<VERB? EXAMINE> <TELL "A door with a little blue man on it." CR>)
          (<VERB? ENTER OPEN>
           <COND (<NOT ,GENTS-ONCE>
                  <SETG GENTS-ONCE T>
                  <TELL "Out of nineteen years of habit, you push the door with the little blue man and walk straight in." CR CR>
                  <TELL "A second-year at the urinal looks over his shoulder at you. You look at him. Somebody's tap drips. \"Um,\" he says." CR CR>
                  <TELL "You walk out backwards, very slowly, and let the door close. By lunch, everyone in the arts building has heard about it." CR>)
                 (T <TELL "Not again. Not ever again." CR>)>)>>

<ROOM LADIES
    (IN ROOMS)
    (DESC "Ladies'")
    (FLAGS LIGHTBIT)
    (OUT TO CAMPUS)
    (EAST TO CAMPUS)
    (ACTION LADIES-F)>

<ROUTINE LADIES-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Pink tiles, a long mirror, and a queue. Nobody looks at you twice. The corridor is back out east." CR>)
          (<==? .RARG ,M-ENTER>
           <COND (<NOT ,LADIES-ONCE>
                  <SETG LADIES-ONCE T>
                  <SETG SCORE <+ ,SCORE 5>>
                  <TELL "You stand in front of the door with the little red woman on it for a long moment, and then you go in." CR CR>
                  <TELL "There's a queue. There is always a queue, you will learn. In the mirror, three girls are fixing their hair and discussing a boy called Daichi. One of them lends you a hair clip without being asked. Nobody screams. Nobody even notices. Somehow that's the strangest part." CR CR>)>)>>

<OBJECT LADIES-DOOR
    (IN CAMPUS)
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
           <TELL "A raked lecture hall smelling of radiators and old coffee. Down at the front, Dr. Ishida, who lectures in everything else, is explaining something with great enthusiasm and no slides. Your usual seat is in the fourth row. The corridor is south." CR>)>>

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
    <COND (<==? ,WINNER ,KENJI>
           <TELL "\"Huh?\" says Kenji. (Try TALK TO, ASK ABOUT, TELL ABOUT.)" CR>)
          (<VERB? EXAMINE>
           <TELL "Kenji Ota, your best friend since middle school: hair that has never met a comb, a Starfall Online guild hoodie, and the slightly haunted look of a tank whose healer hasn't logged in for a week.">
           <COND (,KENJI-TOLD <TELL " He knows now, and keeps sneaking looks at you, as if checking you're still there.">)
                 (T <TELL " He doesn't know it's you.">)>
           <CRLF>)
          (<VERB? TALK-TO> <KENJI-TALK>)
          (<VERB? CONFESS> <CONFESS ,KENJI>)
          (<VERB? KISS>
           <COND (<AND <==? ,ANSWERER ,KENJI> <==? ,ANSWER 3>>
                  <TELL "Kenji goes red to the tips of his ears, and kisses you back, very carefully, as if you might break." CR>)
                 (T <TELL "Kenji would die on the spot. Better not." CR>)>)
          (<VERB? GIVE>
           <COND (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <SETG KENJI-LOVE <+ ,KENJI-LOVE 1>>
                  <TELL "Kenji eats the pudding in two bites. \"Kenta used to buy me these,\" he says, and looks at you strangely." CR>)
                 (<==? ,PRSO ,BLUE-CAPSULE>
                  <TELL "\"Huh,\" says Kenji. \"Looks like a healing potion.\" He gives it back. \"Don't waste it.\"" CR>)
                 (T <TELL "Kenji looks at it, puzzled, and hands it back." CR>)>)
          (<VERB? TELL-ABOUT ASK-ABOUT> <KENJI-TOPIC>)>>

<ROUTINE KENJI-TALK ("AUX" L)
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
    <COND (<==? .L 1> <TELL "He tells you about Thursday's raid. Without a healer, they wiped eleven times. \"Kenta would've kept me alive,\" he says, gloomily." CR>)
          (<==? .L 2> <TELL "He shows you a crane-game plushie on his phone: a fat tanuki with a leaf on its head. \"I'm getting it this week,\" he says. \"I have a system.\"" CR>)
          (<==? .L 3> <TELL "He asks if you play Starfall. You say a little. He shows you his tank. You know every piece of his gear, and where he got it, and you very carefully say nothing." CR>)
          (T <TELL "He talks about nothing for a while, the way you two always did. It's nice. It's almost like normal." CR>)>>

<ROUTINE KENJI-TOPIC ()
    <COND (<==? ,PRSI ,TRUTH> <TELL-TRUTH ,KENJI>)
          (<EQUAL? ,PRSI ,FEELINGS> <CONFESS ,KENJI>)
          (<EQUAL? ,PRSI ,FESTIVAL ,NIGHT-TOPIC> <ASK-OUT ,KENJI>)
          (<==? ,PRSI ,GAME-TOPIC>
           <TELL "\"Raid Night is Thursdays,\" says Kenji. \"Or it was. Our healer's gone. You don't... heal, do you?\" He looks at you hopefully." CR>)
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
    <COND (<==? ,WINNER ,YUI>
           <TELL "Yui looks at you, puzzled. (Try TALK TO, ASK ABOUT, TELL ABOUT.)" CR>)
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
                 (T <TELL "Yui smiles and shakes her head." CR>)>)
          (<VERB? TELL-ABOUT ASK-ABOUT> <YUI-TOPIC>)>>

<ROUTINE YUI-TALK ("AUX" L)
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
    <COND (<==? ,PRSI ,TRUTH> <TELL-TRUTH ,YUI>)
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
           <SETG KENJI-LOVE <+ ,KENJI-LOVE 3>>
           <TELL "Kenji laughs. Then he stops laughing, because you've told him about the raid in second year when he tanked for six hours with a fever and made you swear never to tell anyone. Nobody else knows about that. Nobody." CR CR>
           <TELL "\"Kenta?\" he says. \"KENTA?\" He sits down on the floor, right there. \"That's why you heal like that,\" he says faintly. \"Nobody heals like that.\" And then, much worse: \"Wait. I told you you looked NICE.\"" CR>)
          (T
           <SETG YUI-TOLD T>
           <SETG YUI-LOVE <+ ,YUI-LOVE 3>>
           <TELL "Yui doesn't laugh. She listens to every word, with her book shut on her finger, the way she listens to a story she's decided to believe." CR CR>
           <TELL "\"You're Kenta,\" she says at last. \"The boy who lent me pens.\" She looks at you for a long time. \"I'm glad I know your name properly now. Both of them.\"" CR>)>>

<ROUTINE ASK-OUT (WHO "AUX" LOVE)
    <SET LOVE <COND (<==? .WHO ,KENJI> ,KENJI-LOVE) (T ,YUI-LOVE)>>
    <COND (<==? ,DATE .WHO>
           <TELL "\"Park gate, Sunday, six,\" says " D .WHO ". \"I haven't forgotten.\"" CR>)
          (,DATE
           <TELL D .WHO " smiles. \"Everyone goes to Sakura Night. I'll see you there.\" (You're already meeting " D ,DATE ".)" CR>)
          (<==? ,DAY 7>
           <TELL "\"It's tonight!\" says " D .WHO ". \"I'm here, aren't I?\"" CR>)
          (<L? .LOVE 4>
           <TELL "\"Sakura Night? Everyone goes,\" says " D .WHO ". \"Maybe I'll see you there.\" It isn't a yes. Not yet." CR>)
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
    <COND (<==? ,WINNER ,KURODA>
           <TELL "\"I do not take orders from first-years,\" says Kuroda. (Try TALK TO, ASK ABOUT, TELL ABOUT.)" CR>)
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
          (<VERB? TELL-ABOUT ASK-ABOUT>
           <COND (<==? ,PRSI ,TRUTH> <KURODA-TRUTH>)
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
    <COND (<==? ,WINNER ,TANAKA> <TELL "\"Welcome to SunnyMart!\" says Mr. Tanaka, to everything." CR>)
          (<VERB? EXAMINE>
           <TELL "Mr. Tanaka, the manager of SunnyMart: round, cheerful, and wearing a SunnyMart cap over a SunnyMart bandana. He has never been seen anywhere else." CR>)
          (<VERB? TALK-TO>
           <COND (,HIRED <TELL "\"Five till nine!\" says Mr. Tanaka. \"Any evening but Sunday! Say WORK when you're ready!\"" CR>)
                 (T <TELL "\"Welcome to SunnyMart!\" says Mr. Tanaka. \"Looking for a JOB? You look like you're looking for a job.\"" CR>)>)
          (<VERB? ASK-ABOUT TELL-ABOUT>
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
    <COND (<N==? ,HERE ,SUNNYMART>
           <TELL "You don't work here. (Mr. Tanaka at SunnyMart hires anyone who can smile.)" CR>)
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

<ROUTINE SATO-F ()
    <COND (<==? ,WINNER ,SATO> <TELL "\"Speak up, dear,\" says Mrs. Sato." CR>)
          (<VERB? EXAMINE>
           <TELL "Old Mrs. Sato, the pharmacist: tiny, sharp-eyed, and older than most of the drawers. She has lived in Sakuragaoka all her life, and remembers all of it." CR>)
          (<VERB? TALK-TO>
           <TELL "Old Mrs. Sato peers at you over her glasses. \"A new face,\" she says. \"Lovely hair. Something for a headache? Something for a heartache? I have both. The second is mostly tea.\"" CR>)
          (<VERB? GIVE>
           <COND (<==? ,PRSO ,PUDDING>
                  <REMOVE ,PUDDING>
                  <TELL "\"For me?\" Mrs. Sato is enchanted. \"Nobody brings old ladies pudding. Nobody brings anyone pudding any more.\"" CR>)
                 (T <TELL "\"Keep it, dear,\" says Mrs. Sato." CR>)>)
          (<VERB? ASK-ABOUT TELL-ABOUT>
           <COND (<EQUAL? ,PRSI ,TANUKI-TOPIC ,CAPSULE-TOPIC ,PINK-CAPSULE ,STATUE>
                  <TELL "\"The tanuki of Sakuragaoka? Oh, dear. My mother used to say: on rainy nights he sets up his machine in the alley behind Sakura Heights, after nine. A new you is a hundred yen. Your old self costs more: ten thousand, she said, though prices go up. And it has to be by the full moon, or it sticks. Ask him yourself, if you find him. He likes a chat. He likes a sweet.\"" CR>
                  <LEARN-LEGEND>)
                 (<==? ,PRSI ,RAIN-TOPIC>
                  <TELL "\"My knees say ">
                  <RAIN-FORECAST>
                  <TELL "\" She pats her knees. \"They're never wrong.\"" CR>)
                 (<==? ,PRSI ,TRUTH> <TELL "Mrs. Sato listens, and nods, and doesn't seem surprised at all. \"Ask me about the TANUKI, dear,\" she says." CR>)
                 (<EQUAL? ,PRSI ,FESTIVAL ,NIGHT-TOPIC> <TELL "\"Sakura Night! I met my husband under the lanterns,\" says Mrs. Sato. \"He was a terrible dancer. Fifty-one years.\"" CR>)
                 (T <TELL "\"At my age, dear, I've forgotten more than that,\" says Mrs. Sato." CR>)>)>>

<ROOM LOWER-STREET
    (IN ROOMS)
    (DESC "Bottom of the Shopping Street")
    (FLAGS LIGHTBIT)
    (NORTH TO MAIN-STREET)
    (EAST TO SECOND-CHANCE)
    (SOUTH TO PARK)
    (ACTION LOWER-STREET-F)>

<ROUTINE LOWER-STREET-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "The bottom of the shopping street, where the arcade gives out. Second Chance, a secondhand clothes shop with a rail of bargains outside, is east. South, the cherry trees of the riverside park, and north, the rest of the street.">
           <SKY>
           <CRLF>)>>

<ROOM SECOND-CHANCE
    (IN ROOMS)
    (DESC "Second Chance")
    (FLAGS LIGHTBIT)
    (WEST TO LOWER-STREET)
    (OUT TO LOWER-STREET)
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
    <COND (<==? ,WINNER ,GORO> <TELL "\"Mm,\" says Goro." CR>)
          (<VERB? EXAMINE>
           <TELL "Goro, of Second Chance: big, bearded, and gentle, with a tape measure round his neck and a mended cardigan with elbow patches." CR>)
          (<VERB? TALK-TO>
           <TELL "\"Everything here's had one owner already,\" says Goro. \"Hand-me-downs, I call them. Good clothes deserve a second life.\" He looks at you, kindly. \"So do people.\"" CR>)
          (<VERB? ASK-ABOUT TELL-ABOUT>
           <COND (<==? ,PRSI ,GOWN>
                  <TELL "\"Princess Seren's Moonveil gown,\" says Goro. \"From that game. Somebody made it for a cosplay contest and never wore it. Four thousand yen, and it took her a year.\"" CR>)
                 (<==? ,PRSI ,BUNNY-TEE> <TELL "\"Twelve hundred,\" says Goro. \"It wants a cute skirt.\"" CR>)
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
;" Midnight, and the end"
;"==========================================================================="

<ROUTINE MIDNIGHT-SCENE ()
    <COND (<NOT <IN? ,BLUE-CAPSULE ,PLAYER>>
           <COND (<IN? ,BLUE-CAPSULE ,DRESSER> <MOVE ,BLUE-CAPSULE ,PLAYER>)>)>
    <COND (<IN? ,BLUE-CAPSULE ,PLAYER>
           <SETG MIDNIGHT T>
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
