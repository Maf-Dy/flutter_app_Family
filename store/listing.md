# Play Store listing, version 2.0

Covers the four modes the app has now: Classic, Pass the phone, Family online and Face-off. If a mode is cut, take out its line and its screenshot. Screenshots are in `screenshots/en` and `screenshots/ar`. Limits: name 30, short description 80, full description 4000, release notes 500.

## English
**Name:** Family Game: Who Wrote It?

**Short description:** Drop a secret name in the bowl, guess who wrote it, and grow your family.

**Full description:**
Everyone secretly writes a name. The names are read out loud. Then the guessing starts: "Did you write…?"

Guess right and that person joins your family, and you go again. Guess wrong and it's their turn. The names never stay on screen, so remembering them is half the fun. The biggest family wins, and so does the last person nobody caught.

Four ways to play:
• Classic: write on your phones, then put them down and play face to face.
• Pass the phone: one phone goes round and everyone types in secret.
• Family online: in the same room, everyone guesses from their own phone and families vote together.
• Face-off: team against team. Who on the other side wrote it? Bet double if you're sure.

Best with 5 to 12 people, from 3 up (Face-off needs 4).

• Only the host needs the app. Friends scan a code and join from their phone's browser.
• No internet needed. Play on your Wi-Fi, or let the app make a hotspot.
• English and Egyptian Arabic.
• No ads and no accounts.

**What's new:** A completely new Family Game: new look, Egyptian Arabic, friends join by scanning a code, a hotspot when there's no Wi-Fi, and new ways to play.

## العربي المصري
**الاسم:** لعبة العيلة: مين كتب إيه؟

**الوصف القصير:** ارمي اسم في الطبق في السر، وخمّن مين كتب إيه، وكبّر عيلتك.

**الوصف الكامل:**
كل واحد يكتب اسم في السر. الأسامي تتقري بصوت عالي. وبعدين يبدأ التخمين: "إنت اللي كتبت…؟"

لو صح، ينضم لعيلتك وتسأل تاني. لو غلط، الدور بقى عليه. الأسامي مش بتفضل على الشاشة، فلازم تفتكرها، وده نص المتعة. أكبر عيلة تكسب، ومعاها آخر واحد محدش قفشه.

أربع طرق للعب:
• كلاسيك: اكتبوا على الموبايلات، وبعدين سيبوها والعبوا وش لوش.
• عدّي الموبايل: موبايل واحد يلف، وكل واحد يكتب في السر.
• العيلة أونلاين: في نفس القعدة، كل واحد يخمّن من موبايله والعيلة تصوّت مع بعض.
• فريق قصاد فريق: مين من الفريق التاني كتبه؟ راهن بالدبل لو متأكد.

أحلى من 5 لـ 12 واحد، وتبدأ من 3 (فريق قصاد فريق محتاج 4).

• صاحب القعدة بس اللي محتاج التطبيق. صحابك يعملوا سكان للكود ويدخلوا من المتصفح.
• من غير إنترنت. العبوا على الواي فاي، أو خلّي التطبيق يعمل هوت سبوت.
• بالعربي المصري والإنجليزي.
• من غير إعلانات ولا حسابات.

**الجديد:** لعبة العيلة بشكل جديد خالص: عربي مصري، دخول بسكان الكود، هوت سبوت لو مفيش واي فاي، وطرق لعب جديدة.

# Play Console answers (draft, check against the final build)

- **Ads:** no. **Sign-in needed:** no. **Target audience:** 13 and over (younger groups bring in the Families policy).
- **Data safety:** the 2023 answer "No data collected" is out of date because of the QR scanner (Google ML Kit). Declare Device or other IDs, and App info and performance (diagnostics), for Analytics; encrypted in transit; not shared. Names and guesses go only to the phones in the room, never to us.
- **Foreground service, type connectedDevice.** Use: keeps the host's phone serving the game to friends' phones over local Wi-Fi or hotspot. If delayed: friends can't open the room. If interrupted: the game ends for everyone. Video: host opens a room, a second phone scans the code and joins, host locks the phone, the "Hosting a game" notification shows, and the second phone keeps playing.
- **Precise location (Android 8 to 12 only):** Android requires it to start a local-only hotspot. Location is never read. Google's location declaration becomes mandatory on 27 January 2027.
