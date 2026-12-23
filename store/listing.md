# Play Store listing, version 2.0 (draft)

Final wording and screenshots wait for the decision on which modes stay. Limits: name 30, short description 80, full description 4000, release notes 500.

## English
**Name:** Family Game: Who Wrote It?

**Short description:** Drop a secret name in the bowl, guess who wrote it, and grow your family.

**Full description:**
Everyone secretly writes a name. The names are read out loud. Then the guessing starts: "Did you write…?"

Guess right and that person joins your family, and you go again. Guess wrong and the turn moves on. The names never stay on screen, so remembering them is half the fun.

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

لو صح، ينضم لعيلتك وتسأل تاني. لو غلط، الدور يروح لغيرك. الأسامي مش بتفضل على الشاشة، فلازم تفتكرها، وده نص المتعة.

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
