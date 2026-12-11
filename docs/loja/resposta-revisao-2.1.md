# Resposta à Apple — Guideline 2.1 (Information Needed)

Resposta pronta ao pedido de informações que a Apple costuma mandar a um
app novo. Colar no App Store Connect: (a) como resposta no Resolution
Center, com o vídeo anexado, e (b) se pedirem, no campo "Notes" de "App
Review Information" (sem o vídeo; as notas de sempre estão em
`docs/loja/formularios.md`).

Antes de enviar:

- Grave a tela **num iPhone de verdade**, com a versão em revisão
  (TestFlight), começando pela abertura do app (veja o roteiro no item 1).
- Confira o número da versão e do build no título da resposta.
- Se a Apple fizer outra pergunta, responda só a ela, neste mesmo tom.
- O texto em inglês, sem o colchete do vídeo, tem cerca de 3.700
  caracteres (abaixo dos 4.000 do campo Notes). Ao mudar, confira.

---

Hello, and thank you for reviewing CapiFind!

**1. Screen recording**
[ANEXAR AQUI: gravação de tela num iPhone real, com a versão em revisão. Roteiro: abrir o app (instalação nova) → pedidos de consentimento/rastreamento, se aparecerem → menu → "Play · Level 1" e jogar até "Found them all!" → uma dica → menu → "Daily Puzzle" → menu → "Shop" ("Restore purchases" no topo, os dois planos com preço, renovação e links, "No ads", pacotes de dicas; tocar num produto até a folha de compra da Apple e cancelar) → "Settings". Apague este colchete antes de enviar.]
Attached: a recording on a physical iPhone, from launch: consent prompts (when shown), menu, a full level, a hint, the Daily Puzzle, the Shop with every in-app purchase and "Restore purchases", and Settings. There is no account, no login and no personal data entry.

**2. Purpose and audience**
CapiFind! is a single-player logic puzzle for teens and adults who enjoy deduction (rated 4+). Each level is a board of colored regions with hidden capybaras: there is exactly one in every row, column and color, and they never touch, not even diagonally. Every level has one solution reachable by logic alone. There are 60 levels and a new Daily Puzzle every day. It works offline; progress stays on the device.

**3. How to use it**
No setup or sample files needed. Tap "Play · Level 1".
- One tap marks a leaf (no capybara); a quick double tap places a capybara. A wrong one costs one of 3 magnifiers.
- Hint: highlights the relevant squares and explains in words why the next move is forced.
- Auto-mark: placing a capybara puts leaves on the squares it rules out. Free in levels 1-5; then a Club feature, or unlocked for one level with an optional rewarded video.
- Menu > "Daily Puzzle": today's board and the last 7 days.
- Menu > "Settings": sound, music, language, auto-mark, "Restore purchases", privacy options (where required), Terms and Privacy Policy.

**4. External services**
- Google AdMob: interstitials only between levels (never before level 6, in the first 5 minutes, or for "No ads"/Club players) and rewarded videos only when the player asks (a hint, +1 magnifier, auto-mark for one level). On first launch Google's UMP shows the consent form where the law requires it and, on iOS, its message followed by the App Tracking Transparency prompt; declining changes nothing in the game. As the app is not published yet, AdMob may serve no ads during review ("No video available right now"); the game works normally without them.
- Apple In-App Purchase (StoreKit 2), see item 7. No own server, accounts, analytics, AI or user-generated content. https://capitermas.vercel.app only hosts the Privacy Policy and Terms of Use.

**5. Regional differences**
None in features. Localized in Portuguese, English, Spanish, French, German and Italian. Prices come from the App Store in local currency. The ads consent form appears only where the law requires it.

**6. What is original**
The one-per-row/column/region rule comes from a known puzzle family. CapiFind! adds:
- Oranges with numbers: how many capybaras are in the squares around them, adding counting deductions.
- Rocks: squares that can never hold a capybara.
- Hints that explain: our solver works step by step like a person and explains each forced move in the player's language.
- A Daily Puzzle and auto-mark.
All levels are generated and checked by our own tool to have exactly one logical solution. All art, music, sounds and code are original.

**7. In-App Purchases**
All in Main menu > "Shop", each always with an active button:
- clube_mensal "CapiFind Club · monthly" (1 month) and clube_anual "CapiFind Club · yearly" (1 year): auto-renewable, same group. No ads, unlimited hints, auto-mark and every past Daily Puzzle. The Shop shows price per period, renewal and cancellation terms, and links to Terms of Use, Privacy Policy and "Manage subscription".
- sem_anuncios "No ads": non-consumable.
- dicas_5 "5 hints" and dicas_20 "20 hints": consumables.
"Restore purchases" is at the top of the Shop and in Settings. If the App Store has not answered yet, the Shop shows "Connecting to the store..." (up to 20 s), then "Try again"; tapping a product asks the App Store again.

Thank you!
