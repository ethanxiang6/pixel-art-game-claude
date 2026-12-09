# A Knight's Road: the script

*Every line of story the game shows, in the order a player meets it, generated from the game's data by `src/core/story_export.gd`. The plan behind it (who everyone is, what happened, why) is in `docs/STORY.md`. Edit the data files named under each heading, not this file; then regenerate it.*

Contents: 1 Prologue · 2 The main line · 3 Everything He Tried · 4 The Two Ends of the Road · 5 Epilogue · 6 Cutscenes · 7 The twelve Keepers and the King · 8 Things that can be read · 9 What people say as the story moves · 10 The twelve towns' own stories · 11 Small text

---

## 1. Prologue

*Source: `data/questlines.gd` (PROLOGUE), Maren's own conversation in `data/npcs.gd`.*

#### 1. A Knight on the Old Road

*Given by nobody (it begins by itself).*

**The offer**

> You wake beside a dead fire in a green country, with a sword, a helm and no orders. A road runs east.
>
> Follow it. Someone will know what a knight is for.

**What the player does**

1. Find the campfire in Greenhollow Meadow
2. Follow the road east to Brindlewick
3. Speak to the guard at Brindlewick's gate

**On finishing**

> Hob: A knight! On this road! Nobody will believe me. Go and see Elder Maren, by the first house. She will want to look at you.

*Then: 40 coins.*

#### 2. The Elder's Welcome

*Given by Hob, Brindlewick.* *Opens: after "A Knight on the Old Road".*

**The offer**

> Hob: Elder Maren has been saying for years that a knight would come. Mostly we let her say it.
>
> She is by the first house. Mind your manners, and do whatever she asks. She usually asks about slimes.

**What the player does**

1. Speak to Elder Maren in Brindlewick

   > Elder Maren: Hob says there is a knight at the gate, and I say Hob has been at the cider, and here you are.
   >
   > She has to sit down. She makes it look as though she had meant to.
   >
   > Elder Maren: Thirty years I have told this village a knight would come up that road. You have made an honest woman of me. Speak to me again when you are ready to be useful.

2. Help Elder Maren with the slimes in the meadow
3. Tell Old Corwin what you have done

**On finishing**

> Old Corwin: Four slimes. In my day it was forty, and they were bigger. Still. It is a start, and you came back, which is the part that counts.

*Then: 50 coins.*

#### 3. Four Legs Good

*Given by Old Corwin, Brindlewick.* *Opens: after "The Elder's Welcome".*

**The offer**

> Old Corwin: A knight on foot is half a knight. Tobin at the stable has a mare nobody can ride.
>
> Win her over. Then ride west to the Stillwater and stand on the dock a while. A horse wants to know you will take it somewhere worth going.

**What the player does**

1. Earn the mare from Tobin at the stable
2. Ride to the dock at Stillwater Shore
3. Return to Old Corwin

**On finishing**

> Old Corwin: She let you ride her to the water and back. Then she is yours. Whistle with F when you want her.

*Then: 60 coins.*

#### 4. Sticks and Stones

*Given by Old Corwin, Brindlewick.* *Opens: after "Four Legs Good".*

**The offer**

> Old Corwin: Now. A sword is honest, but some things are best killed from a distance.
>
> You carry a bow. Press [R] to draw it. Arrows are a stick and a piece of gravel; press [C] to make five. Go into Whisperwood and practise on something.

**What the player does**

1. Gather sticks
2. Gather gravel
3. Defeat Moss Slimes in Whisperwood
4. Return to Old Corwin

**On finishing**

> Old Corwin: You kept your distance and you kept your arrows. Good. The forest is the easy part of the road east.

*Then: 70 coins.*

#### 5. Smoke on the Moor

*Given by Old Corwin, Brindlewick.* *Opens: after "Sticks and Stones".*

**The offer**

> Old Corwin: East of the wood the rain never stops. There is a ramen stall on the moor road; the woman who keeps it hears everything.
>
> Eat. Listen. Help her if she asks. Then come and tell me what the road says.

**What the player does**

1. Find the ramen stall on Rainmoor Road
2. Help Hana at the ramen stall
3. Return to Old Corwin

**On finishing**

> Old Corwin: Bandits on the moor and wisps over the road. And a sealed gate beyond it. Maren will want those embers. She has been waiting a long time to make that sigil.

*Then: 80 coins.*

#### 6. Cold Fire

*Given by Elder Maren, Brindlewick.* *Opens: after "Smoke on the Moor".*

**The offer**

> Elder Maren: You have been useful, and you have been patient. I will tell you why I waited for a knight.
>
> Twelve great beasts hold this kingdom. Nobody remembers it whole. The first step is a gate, and the gate wants a sigil.

**What the player does**

1. Open the gate at Emberfall for Elder Maren
2. Return to Elder Maren

**On finishing**

> Elder Maren: The gate is open. Then it has begun. Go east along the King's Road to Aurelle and find the Castellan. Tell him Maren sent a knight.

*Then: 90 coins.*

#### 7. The Gate at Emberfall

*Given by Elder Maren, Brindlewick.* *Opens: after "Cold Fire".*

**The offer**

> Elder Maren: Beyond the gate the road belongs to bandits. It has for years.
>
> Clear enough of them that the guard dares to keep the gate open, then walk through it.

**What the player does**

1. Defeat Bandits near Emberfall
2. Speak to the second guard at Emberfall Gate

   > Gate Guard: Six of them? On your own? ...Right. Right. I am opening it.
   >
   > Do not tell the sergeant I said so, but I had stopped believing there was anything on the other side.

3. Pass through the gate onto the King's Road

**On finishing**

> The King's Road runs east, wide and broken. Somewhere along it is a city.

*Then: 100 coins.*

#### 8. The Wider World

*Given by Gate Guard, Emberfall Approach.* *Opens: after "The Gate at Emberfall".*

**The offer**

> Gate Guard: Aurelle is at the end of this road. Castellan Odric runs the garrison there; he has work for anyone who can hold a sword.
>
> Touch the waystones as you go. This is a long country.

**What the player does**

1. Reach Aurelle, the Crown City
2. Present yourself to Castellan Odric

**On finishing**

> Castellan Odric: Maren sent you. Then she was right, and I owe her a drink.
>
> Twelve beasts. Twelve places nobody goes. Every town between here and the bottom of the world has someone who will tell you about theirs. Start where you like. Start here, if you want work.

*Then: 150 coins.*

### Elder Maren's own conversation (Brindlewick)

*What she says when spoken to outside a quest. Each is the first whose condition holds.*

**after_four**  (when `quest:wardens_road:done & released:4`)

> Four of them. You have never managed four. Listen to me: sit by the fire tonight, the square one, where people can see you.
>
> Whatever you find, on whatever road Corwin has been muttering about: I did the only thing I could think of. That is all the defence I have, and I have had thirty years to find a better one.

**after_one**  (when `quest:wardens_road:done & released:1`)

> You have been remembering. No, do not tell me which. I can see it in how you are standing.
>
> Was it a good one, the one that came back? ...Good. They were mostly good ones. I should know.

**after**  (when `quest:wardens_road:done`)

> The gate stands open. Whatever waits beyond, go carefully, knight.

**road_go**  (when `stage:wardens_road:2`)

> Take the sigil to the guard at Emberfall, east beyond the moor.

**road_turnin**  (when `stage:wardens_road:1 & has:ember:2`)

> Cold fire. Yes, this will do.
>
> Here. The Warden's Sigil. Show it to the guard at Emberfall and the gate will open.

**road_missing**  (when `stage:wardens_road:1`)

> You had the embers, did you not? Bring two and I will forge the sigil.

**road_wait**  (when `quest:wardens_road:active`)

> Two wisp embers from Rainmoor, and the sigil is yours.

**road_offer**  (when `quest:slime_trouble:done`)

> The eastern road ends at Emberfall Gate. A Warden sealed it, and the guard opens it only for one who carries a sigil.
>
> I can forge one, but it needs the cold fire of wisps. They drift along Rainmoor Road, past Whisperwood.

- choice: "I will bring the embers."
- choice: "Later."

**slime_turnin**  (when `stage:slime_trouble:1`)

> The meadow is quiet again. You have our thanks, and a little coin.
>
> Tobin at the stable has a mare that needs a rider. Speak with him. And come see me again when you are ready for the road east.

**slime_wait**  (when `quest:slime_trouble:active`)

> The slimes still trouble Greenhollow. Four of them, west of here.

**intro**

> She looks at you for rather longer than is polite. At the helm, mostly. At the buckles.
>
> Elder Maren: Ah. A knight on the old road. We have not seen one since the Wardens sealed the passes. ...Forgive me. You put me in mind of someone.
>
> Elder Maren: I am Maren, elder of Brindlewick. If you mean to help this kingdom, start small: the meadow west of here is thick with slimes. You were always... a knight is always better for having something to do.

- choice: "I will clear them."
- choice: "Not now."

---

## 2. The main line: The Stopped Kingdom

*Source: `data/story.gd` (QUESTS).*

### Act I

#### 1. The Archivist's Question

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: the prologue is finished.*

**The offer**

> Archivist Lune: You are the knight Maren sent. Good. Can you read the old court script? No. Nobody can. Can you walk up a hill?
>
> There is a ring of standing stones above the King's Road. Twelve of them. I have been up there forty times and I am no longer sure I am seeing what is there, or what I expect to be there.
>
> Go and look at them with eyes that have no theory. Then come and tell me what you saw.

**What the player does**

1. Climb the hill path from the King's Road to the standing stones
2. Tell Archivist Lune what you saw

   > Archivist Lune: Twelve stones. A month on each. A name under each month, in a script I cannot read, and a date I can.
   >
   > It is the same date on all twelve. I thought I had made that up.


**On finishing**

> Archivist Lune: And the socket in the middle. You saw that too. Then it is real, and something is meant to go in it.

*Then: 120 coins.*

#### 2. The Gap in the Ledgers

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "The Archivist's Question".*

**The offer**

> Archivist Lune: I keep the city's records. I should say: I keep what there is. Come and look at this ledger.
>
> Grain tallies. Every day, in the same hand, for sixty years. And then on one night, in the middle of a line, they stop. The next entry is the following morning, in different handwriting, and it does not mention the gap.
>
> It is the date on the stones. Every book in this archive does the same thing on the same night. Ask the oldest people you can find what happened. I have asked. I would like to know whether they say to you what they say to me. And ask them about the bell. They all mention the bell.

**What the player does**

1. Ask Mother Edda in Aurelle what she remembers

   > Mother Edda: Thirty years ago? I was a girl. It was a hard winter. It has been a hard winter ever since, has it not, or a hard something.
   >
   > I remember the bell. I remember thinking it had rung too many times. And then I remember the next morning. I could not tell you what was in between. I do not think anything was.

2. Ask Old Corwin in Brindlewick

   > Old Corwin: That night? I was on the road with a cart. The horse stopped. Would not go on. Stood there shaking till it was light.
   >
   > I have never told Maren that. She gets a look.

3. Take the lift down to Deepforge and ask Thane Borik how many times the bell rang

   > Thane Borik: How many? You come down my lift to ask a bellfounder how many? Twelve. It is always twelve at midnight. That is what midnight is.
   >
   > ...Thirteen. All right. Thirteen. They say the old master rang it himself, with his own hands, and was never seen above the belfry again. We do not speak of it. The great bell has not been right since; you will hear it yourself, at the wrong hours.
   >
   > There is no thirteenth hour, knight. It is the first thing an apprentice is taught. So do not ask me what it was that he rang.

4. Return to Archivist Lune

   > Archivist Lune: The bell. A horse that would not walk. And nothing in between. Yes. That is what they say to me.
   >
   > And thirteen strokes, from a guild that has not miscounted an hour in five hundred years. So it is not that nobody wrote that night down. It is that there was nothing to write. A night with a hole in it, and the hole is exactly one hour wide.


**On finishing**

> Archivist Lune: I am going to say something unscholarly. I do not think that night ever finished.

*Then: 160 coins.*

#### 3. One Stone Lit

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "The Gap in the Ledgers".*

**The offer**

> Archivist Lune: I have no more questions that walking can answer. The towns have beasts; Castellan Odric will tell you that is your proper work, and he is right.
>
> But do this for me. When you have put one of the twelve down, come back by way of the hill. I want to know if the stones care.

**What the player does**

1. Release one of the twelve great beasts
2. Return to the Twelve Stones
3. Tell Archivist Lune

   > Archivist Lune: Lit. One of them is lit. I went up at dawn and stood there like a fool with my mouth open.
   >
   > And there is word from that country. The weather has changed there. Do you understand me? The weather has not changed anywhere in this kingdom since before I was born.


**On finishing**

> Archivist Lune: The beasts are holding the months. Kill a beast and the month moves on. I have it nearly right. I can feel that I have it nearly right, which is the most irritating feeling there is.

*Then: 220 coins, cutscene "The First Stone".*

#### 4. Names Under the Stones

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "One Stone Lit".*

**The offer**

> Archivist Lune: I have worked out the script. Not all of it. Enough for names.
>
> I need three lit stones to check my reading against, and I need the old palace rolls, and the only fair copy of those is under the mountain with the Lorekeeper of Deepforge, who does not lend.
>
> She might read from them aloud, to a knight. Take her these three names and ask her who they were.

**What the player does**

1. Release three of the twelve
2. Read the lit stones on the hill
3. Ask Lorekeeper Ysolde in Deepforge who they were

   > Lorekeeper Ysolde: Who wants to know? Lune. Of course. Tell her the rolls do not leave this room.
   >
   > Read me the names. ...Yes. Yes, I have them. All three. And nine more beside them on the same page, under one heading.
   >
   > The heading is THE KEEPERS OF THE MONTHS, BEING THE HOUSEHOLD OF THE KING. They were not beasts, knight. It is a list of people. A smith. A gardener. A bell-ringer.

4. Bring the answer to Archivist Lune

   > Archivist Lune: The household. The King's own household, one for every month.
   >
   > Then what you are killing has a name. They all do. I wish I had not wanted to know that quite so much.


**On finishing**

> Archivist Lune: It changes nothing about what has to be done. I notice it changes how I feel about asking you to do it.

*Then: 300 coins, cutscene "The Household".*

### Act II

#### 5. What Corwin Would Not Say

*Given by Old Corwin, Brindlewick.* *Opens: after "Names Under the Stones", 4 of the twelve released.*

**The offer**

> Old Corwin: Sit down. You have a look I have seen on Maren. You have been remembering things.
>
> Do not tell me what. I am an old man and I sleep badly enough. But there is a road I ought to have told you about, and I did not, because I went down it once, the year my beard went grey, and I have been trying not to think about it ever since.
>
> South of the King's Road, where the brambles close over. Nobody uses it. Because of the stones. Go and ask Maren first if you like. She will tell you I talk too much.

**What the player does**

1. Ask Elder Maren about the road

   > Elder Maren: Corwin talks too much.
   >
   > ...Go, then. I will not stop you. I could never stop you. Only come back by the fire afterwards, whatever you find. Promise an old woman that.

2. Take the overgrown road south from the King's Road
3. Speak to the man among the stones

   > Tam Ashby: ...Ah.
   >
   > Give me a moment. I will be all right in a moment. It is only that you are usually lying down when I see you.


**On finishing**

> Tam Ashby: Tam Ashby. Warden of this road, when it was one. You do not know me. You never do. I know that helm better than my own face.

*Then: 260 coins.*

#### 6. The First Stone and the Last

*Given by Tam Ashby, The Road of Fires.* *Opens: after "What Corwin Would Not Say".*

**The offer**

> Tam Ashby: Thirty years ago, the morning after the bell, I found a knight lying dead under the city wall, by the postern. No wound on them. I buried them decently and put up a stone.
>
> A week later I found another, a pace to the west of the first. Same armour. Same helm. I thought: a brother. I buried that one too.
>
> Then another. I stopped thinking it was brothers. I do not find you where you fall, you understand. I find you here, on my road, one pace further west each time, laid out as though somebody had carried you. Nobody carries you. I have sat up and watched. Walk the road, end to end. The first stone is at the eastern end, by the city wall. The newest is at the west. Look at both and then tell me I am mad. I would take it as a kindness.

**What the player does**

1. Walk east to the first stone, under the city wall
2. Walk west to the newest stone
3. Return to Tam Ashby

   > Tam Ashby: The first is worn smooth. The last has this month's moss on it and no more.
   >
   > And the fire-pit beside the last one is warm. It is always warm. Somebody lights it. I have never once caught them at it.


**On finishing**

> Tam Ashby: Ten thousand nine hundred and fifty-seven. I count them every dawn in case I have got it wrong. I have never got it wrong.

*Then: 300 coins.*

#### 7. Somebody Lights It

*Given by Tam Ashby, The Road of Fires.* *Opens: after "The First Stone and the Last".*

**The offer**

> Tam Ashby: You always come from the west and you always go east and you never get there. Something on the road, or the cold, or nothing at all: you just stop. And the next night there is a fire, and in the morning you are beside it, walking east.
>
> I stopped asking your name the second year. You never had one.
>
> Do something for me that you have never done. Every other time, the fire was lit for you. Light one yourself. Any of the cold pits. I want to see whether the road notices.

**What the player does**

1. Gather sticks for a fire
2. Lay a fire in a cold pit, halfway down the Road of Fires
3. Return to Tam Ashby

   > Tam Ashby: It took. Look at that. Thirty years of cold pits and that one is burning.
   >
   > You have never got this far east before. Not once. Something is different this time. It may be that there is less holding the year than there was.


**On finishing**

> Tam Ashby: The road ends at the old postern of Aurelle. It is locked from the inside. It has been since the night I found the first of you. I would knock.

*Then: 320 coins.*

#### 8. The Postern

*Given by Tam Ashby, The Road of Fires.* *Opens: after "Somebody Lights It".*

**The offer**

> Tam Ashby: I was a warden. I took the King's coin. So I will tell you what a warden is not supposed to tell.
>
> The night before I found the first of you, a rider came out of that postern at a gallop, going west, and the door was barred behind them. A grey-haired woman, riding like a girl. And a boy in a guard's coat stood on the wall above it and watched her go, and did not raise the alarm.
>
> The boy is Castellan now. Go and knock on his door from this side. I should like to be there, but somebody has to mind the stones.

**What the player does**

1. Walk the Road of Fires to its eastern end
2. Knock at the postern, and face Castellan Odric

   > Castellan Odric: The watch says there is a knight at the postern. Nobody has come to the postern in thirty years. I knew who it would be before I got down the stairs.
   >
   > How many? ...Say it again.
   >
   > I was nineteen. I was told to bar that door and tell no one what was under the city, and I have done both of those things every day since. I was not told about any stones.


**On finishing**

> Castellan Odric: The King is not dead. He went down under the city that night and he did not come up, and I locked the door after him because he ordered me to. That is the thing I have kept. I have kept it very well. I am beginning to think I should be ashamed of how well.

*Then: 400 coins, cutscene "The Postern".*

### Act III

#### 9. The Nursery Key

*Given by Castellan Odric, Aurelle, the Crown City.* *Opens: after "The Postern", 8 of the twelve released.*

**The offer**

> Castellan Odric: I will not open the door under the city. Do not ask me. He ordered it shut and I am the last man alive who took an order from him, and if that stops meaning anything then I do not know what the last thirty years were.
>
> But he gave no order about the nursery. Nobody did. It was simply shut, that night, and nobody has had the heart.
>
> Here. It is the small key. I have carried it so long it has worn a mark in my coat. The door is past the keep, at the east end. Go alone.

**What the player does**

1. Find the door of the nursery wing, at the east end of Aurelle
2. Walk into the garden behind the nursery
3. Speak to the woman under the pear tree

   > Elder Maren: They sent a boy to Brindlewick on a fast horse. He said the nursery door was open. I was on the road before he had finished saying it.
   >
   > Thirty years I have not come east of that meadow. I did not think these knees would do it. It turns out they only wanted a reason.


**On finishing**

> Elder Maren: Sit down by me. On the bench. Mind the little sword. I have something to tell you, and I have told it to you before, and this time I should like it to keep.

*Then: 420 coins.*

#### 10. What Maren Kept

*Given by Elder Maren, The Princess's Garden.* *Opens: after "The Nursery Key".*

**The offer**

> Elder Maren: I was nurse to the King's daughter. From the day she was born. Her mother did not live to hold her, so I did.
>
> She had the Grey Sleep, in her nineteenth year. There is no cure. The whole household spent that year trying to give her one more good day apiece, and I think they managed it, mostly.
>
> On the last night of December she asked to be dressed in her armour. I did the buckles. At midnight the bell rang twelve, and then it rang once more, and I was looking straight at her, and the bed was empty.
>
> Not dead. I have seen dead. Gone, like a word you had a moment ago. And I knew, the way you know a pan is hot, that she had not been saved and she had not been let go. She had been dropped.

**What the player does**

1. Stand a while under the pear tree
2. Hear the rest from Elder Maren

   > Elder Maren: I rode west that night. I do not know why west. I rode until the horse would not, and in a meadow at the far end of the old road I found a knight lying by a dead fire, with no mark on them, in armour I had buckled myself. Not breathing.
   >
   > I sat by them until dark. Then I lit the fire, because I could not think what else to do with my hands. And in the morning the knight was breathing, and got up, and did not know me, and walked east.
   >
   > So I lit it again. Every night. Thirty years. I never knew if it was a kindness. Every night I thought, perhaps tonight I let her rest. And then I thought of you waking in the dark with nothing at all, and I lit it.


**On finishing**

> Elder Maren: I cannot tell you who you are. I have tried, more than once. It does not keep; it is gone from you by morning. You have to get there on your own feet. I think this time you might. You have never come this far.

*Then: 440 coins.*

#### 11. Numer's Account

*Given by Elder Maren, The Princess's Garden.* *Opens: after "What Maren Kept".*

**The offer**

> Elder Maren: I can tell you what I saw. I cannot tell you how it was done; I was a nurse, not a Keeper.
>
> Sister Numer wrote everything down. Everything. She counted the linen. If there is an account of that night it is in her hand, and her pupil has it: the watcher at the Astral Court, Vael, who counts the dark.
>
> And there was a boy who squired for Cassiel. He will be an old man. He carries a letter. Ask them both, and then come back and tell me whether I was right to keep lighting it.

**What the player does**

1. Ask Vael at the Astral Court for Sister Numer's account

   > Vael: I wondered when someone would ask. I have had it thirty years and I have read it once.
   >
   > It is the night, in order. The King refuses to go down and turn the year. He has the twelve brought to the Keepers' Hall and asks them, one at a time, in the order of the year, to hold their months where they stand, and she writes down what each of them said. Eleven lines. Then Cassiel says no.
   >
   > Then there is a gap. Then, in her hand: He asked again. Not as the King. Cassiel has agreed. Then: the bell-ringer has gone down. And under that, in a hand that is not hers: I will not turn it. A. R.
   >
   > And the very last line, crowded in at the bottom, where the ink runs out: The child is not in the bed. Nobody has told him.

2. Ask Herald Seren about Cassiel

   > Herald Seren: I was his squire. I polished that armour. I know what he became and I know what he asked for, because I am the one he asked.
   >
   > He kept himself longer than any of them. Years. Long enough to write. He wrote: send someone who will not hesitate. He did not know who he was asking for. I do not think I could have carried the letter if I had.
   >
   > He told her the year turns whether anyone is ready or not, and that it was a mercy. Then he was the one who stopped it. He knew exactly what he was doing. That is what the wings are, knight. That is the whole of what he fell from.

3. Return to Elder Maren in the garden

   > Elder Maren: Nobody has told him. No. Nobody could. He was already under the city with the door barred, and the only people who knew the bed was empty were me, and a woman turning into something with a thousand hands.
   >
   > So he has sat there thirty years keeping a girl alive who is not there to be kept. And she has spent thirty years dying on a road, because he will not let midnight come.


**On finishing**

> Elder Maren: You asked me nothing. You never do. But I will answer it anyway: yes. I think I was right to light it. I think it is the only thing in all of this that anybody did for her and not for themselves.

*Then: 480 coins, cutscene "One Stroke Too Many".*

#### 12. Eleven Lines

*Given by Elder Maren, The Princess's Garden.* *Opens: after "Numer's Account".*

**The offer**

> Elder Maren: She wrote down what each of them said. Of course she did. And she would not have carried it away with her; Numer never took a paper out of the room it belonged to.
>
> The room is still there. The Keepers' Hall, under the keep, where the Keepers sat. Twelve chairs and his. I was never let into it. Nurses were not.
>
> Odric will have the key. Odric has the key to everything. Go and read it where it lies, and then come and tell me one thing: whether any of them said no.

**What the player does**

1. Ask Castellan Odric for the key to the Keepers' Hall

   > Castellan Odric: The Keepers' Hall. I stood outside that door, that night. I heard the bell-ringer come out crying. I was nineteen; I thought he had been dismissed.
   >
   > Take it. I am running out of doors to stand in front of.

2. Go down to the Keepers' Hall, by the keep in Aurelle
3. Read what was left at the chair of December
4. Find the chair nobody sat in
5. Read what is at the head of the table
6. Tell Elder Maren whether any of them said no

   > Elder Maren: One said no, and was asked again. One said it was an order. And one was not even in the room.
   >
   > Fenna. Out in the snow after a deer for my girl, and he bound her to it without so much as sending a rider. I had not known that. I do not think I wanted to.
   >
   > Eleven lines, and not one of them says: for the King. Did you see that? They say: for her. They say: will she eat. He was the only one in that room who was doing it for himself, and he was the only one who did not know it.


**On finishing**

> Elder Maren: Well. Now you have stood where they stood. You had better go and tell their people. They ought to hear it from somebody who has read the slips.

*Then: 480 coins.*

#### 13. What They Were

*Given by Elder Maren, The Princess's Garden.* *Opens: after "Eleven Lines".*

**The offer**

> Elder Maren: There are people in this kingdom who have spent thirty years living next door to a monster and never knew it had been somebody's aunt.
>
> You know now. They ought to. Not to make it harder. Because when it is over they will want to have known.
>
> Start with the ones under the sky. Tell them who their beast was. You have the names; Lune will have written them on your hand by now.

**What the player does**

1. Tell Jarl Sigrun who the White Death was

   > Jarl Sigrun: Fenna. My mother's sister. She rode out after a white hart and the hound came back without her. We put her name on the wall with the others the Death took.
   >
   > We put her name on the wall of the thing she became. Well. That is a northern sort of joke. She would have laughed.

2. Tell Sun-Speaker Isra who the Sun Tyrant was

   > Sun-Speaker Isra: I carried his cup. Taliesin of Tal, who was crowned on the Stone and gave the high crown to his brother because he preferred the sky. He would stand there at noon with his arms out.
   >
   > He kept the long light. Of course he did. Of course that is what it turned into. He never could bear for a good day to end.

3. Tell Windwarden Aeris who the Storm Herald was

   > Windwarden Aeris: My mother flew hawks from the high stair. Aelwyn. She said a bird only goes when it is sure of somewhere to come back to.
   >
   > She never came back. I thought the storm took her. It is worse and better than that. She is the storm. She has been over my head the whole time.

4. Tell Castellan Odric who the Last Titan was

   > Castellan Odric: Marshal Bryn. He taught me to stand a watch. He used to say a wall was a promise that the people inside it would be the same people tomorrow.
   >
   > He is what walked out of the east with a tower in its fist. I manned a wall against him for thirty years and called him the Titan. He would have approved of the wall. That is the horrible part.

5. Tell Archivist Lune who the Rootmother was

   > Archivist Lune: Hesper. The gardener. The woman in the dream who asked to be let out.
   >
   > I burned my notes on that dream. I am going to write them out again from memory, and this time I am going to put her name at the top of the page.

6. Return to Elder Maren

   > Elder Maren: They took it the way people take things here. Badly, and then they put the kettle on.
   >
   > It will matter to them afterwards. Things you were told in time always do.


**On finishing**

> Elder Maren: That is the half of them. The rest are under the ground, where it is harder to say a thing out loud.

*Then: 500 coins.*

#### 14. The Ones Below

*Given by Elder Maren, The Princess's Garden.* *Opens: after "What They Were".*

**The offer**

> Elder Maren: Deepforge. Brimhold. The Last Lantern. I have never seen any of them and I do not suppose I shall.
>
> The people down there have had it worst and said least. Tell them gently. Or tell them the way you tell everything, which is to stand there in a helm until they have finished talking.
>
> And then come back. There is one more who ought to be told, after these.

**What the player does**

1. Tell Thane Borik who the Bell Keeper was

   > Thane Borik: Old Tollan. Master of my guild before I was apprenticed. He rang the hours for fifty years and never once got one wrong.
   >
   > And they asked him to ring a thirteenth. You do not know what you are saying, knight. That man would have cut his hand off first. He must have loved somebody very much.

2. Tell Lorekeeper Ysolde who the World Eater was

   > Lorekeeper Ysolde: Garran the Provider. Keeper of the granaries. I have his accounts; he never let a barn stand full while a table stood empty.
   >
   > My book says the serpent ate a kingdom. It was feeding one. It simply could not stop. Give me a moment. I have to change a chapter heading.

3. Tell Ashmother Kessa who the Crimson Wyrm was

   > Ashmother Kessa: Brannoch. Say it again. ...That was my father's name.
   >
   > The King came down here the autumn before, with his guard and a sword he never paid for, to cut the heart out of my father's old wyrm. Somebody had told him a wyrm's heart burns out any sickness. He struck first and missed, and the guard burned, and my father dragged him out of the Cathedral by the collar.
   >
   > And two months later that same King asked him to hold February still, and he did it. For the girl. They told me the Wyrm ate him. Go away for a little while, knight. Come back, but go away.

4. Tell Old Garrick who the Mountain Maw was

   > Old Garrick: Durra. Forty years on the same seam, her and me. She could carry two men's ore, and I saw her carry the King's girl through the deep workings on her shoulders, the summer before.
   >
   > The mountain woke up angry and I thought: that is not like a mountain. It was not the mountain. It was Durra, and somebody had asked her to hold still.

5. Tell the Lamplighter who the Abyssal Eye was

   > The Lamplighter: Orrin. I trimmed his wicks. He said the dark month was where the old year went to be forgotten, and that somebody had to watch it go so nobody else need look.
   >
   > Nothing has been forgotten down there in thirty years. It has all been piling up, and looking back at him. Of course he became an eye. What else was there for him to become?

6. Return to Elder Maren

   > Elder Maren: A wyrm's heart. Yes. He tried everything, that year, before he tried the worst thing. I had forgotten the wyrm.
   >
   > He was not a bad man, you know. I should like you to go down there knowing that. He was a man who could not put a thing down.


**On finishing**

> Elder Maren: There is one more who ought to be told, and he is under the city, and I am too old for stairs. That one is yours.

*Then: 600 coins.*

### Act IV

#### 15. The Empty Socket

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "The Ones Below", 12 of the twelve released.*

**The offer**

> Archivist Lune: Twelve. All twelve stones are lit. I can see the hill from my window at night now; it looks like a town.
>
> And the socket. I have had my theory about the socket for a year and I have not wanted to say it. Go up and look, and then tell me the shape of it. I want to hear it from someone else first.

**What the player does**

1. Look into the socket at the heart of the Twelve Stones
2. Tell Archivist Lune it is the shape of a key

   > Archivist Lune: A key. It is cut for a key. The year is a lock, knight, and the twelve were the wards of it, and there was always one thing more that turned.
   >
   > Under the city there is a clock. I have found it in the oldest plans. Every monarch of this kingdom has gone down to it once a year, at midnight, alone. The plans call it the Year-Clock, and they do not say what it is for, because everybody knew.

3. Ask Castellan Odric to open the door under the city

   > Castellan Odric: You need not say it. I have been standing in front of that door since yesterday.
   >
   > He ordered me to let no one down. I have decided he was not himself when he gave that order. And I have decided I should have decided that twenty-nine years ago. Both of those are going to be hard to live with. I intend to manage.


**On finishing**

> Castellan Odric: It is open. I am coming with you as far as my legs go. Do not argue; I outrank you, and I locked it.

*Then: 700 coins, cutscene "Twelve Lit".*

#### 16. The King's Undercroft

*Given by Castellan Odric, Aurelle, the Crown City.* *Opens: after "The Empty Socket".*

**The offer**

> Castellan Odric: Nobody has been down there in thirty years. I do not know what thirty years of one night does to a place.
>
> He will be at the bottom. There is a small room and a chair. I carried the chair. I remember thinking it was a poor sort of chair for a king, and he said it was the one from the nursery.
>
> Whatever he says to you, he is not saying it to you. Remember that when it gets hard.

**What the player does**

1. Go down the stair under Aurelle
2. Cross the King's Undercroft
3. Reach the door at the bottom

**On finishing**

> The door is plain wood. There is a light under it, the colour of a quarter to midnight. Someone on the other side is speaking, very quietly, to nobody.

*Then: 800 coins.*

#### 17. The Hollow Throne

*Given by nobody (it begins by itself).* *Opens: after "The King's Undercroft".*

**The offer**

> Behind the door there is a small room, and in the room a chair.
>
> Thirty years. Ten thousand nine hundred and fifty-seven fires. You have never come this far.

**What the player does**

1. Go in
2. Wake the Hollow King

**On finishing**

> His hand is still on the key.

---

## 3. Everything He Tried

*Source: `data/story.gd` (CURES).*

#### 1. The Physicians' Accounts

*Given by Lorekeeper Ysolde, Deepforge Hold.* *Opens: after "Names Under the Stones".*

**The offer**

> Lorekeeper Ysolde: You again. Sit. The rolls you had me read go on after the list of names, and I have not been able to leave them alone.
>
> It is the King's privy purse for one year. The last one. Six physicians of Tal, paid in gold and then paid again to stay. A hunt, provisioned for a month. A sword, never settled. A gardener's bill for a single day, with no sum entered: only the word gratis.
>
> He spent a kingdom on one bed. I should like to know what he bought with it. I am too old for the surface; you are not. Ask the old ones up top what they saw go by, and then take the list to the Archivist. She will pretend she has not been wondering.

**What the player does**

1. Ask Mother Edda in Aurelle what she saw go by, that year

   > Mother Edda: The year the King's girl was ill? Oh, I remember the wagons. Physicians, with their own tents, who would not sleep indoors. A huntress going north with one hound.
   >
   > And the King himself riding out in the autumn with forty of the guard, all polished. He came back alone, on foot, with his arm in a sling. Nobody asked. You did not ask him things, that year.

2. Take the accounts to Archivist Lune in Aurelle

   > Archivist Lune: The privy purse. She let you see the privy purse. She has never once let me see the privy purse.
   >
   > A hunt in the north in November. Physicians in June. A sword from the under-forges. I can place all of those. Things that were paid for leave marks, knight. Go where the money went.


**On finishing**

> Archivist Lune: I shall keep a page for it. Everything He Tried. It wants a better title. ...No. It does not.

*Then: 200 coins.*

#### 2. The White Hart

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "The Physicians' Accounts".*

**The offer**

> Archivist Lune: Provisions for a month's hunting, drawn at Hrimhold in November. One rider, one hound. There is a northern story that the blood of the white hart cures any sleep but the last.
>
> It does not, by the way. I have looked. It is only a deer. But somebody rode out after it, and up there the place a hart is taken is always marked. Find the cairn on the Rime Fields.

**What the player does**

1. Find the hart's cairn on the Rime Fields
2. Ask Jarl Sigrun in Hrimhold about the hunt

   > Jarl Sigrun: You found Fenna's cairn. Then you know she never loosed. My grandmother had it from the hound-boy: she had the hart at twenty paces and unstrung her bow.
   >
   > She knew the blood was only blood. She told the King so in his own hall. And then she rode out anyway, because the girl was at the window and wanted there to be a hart.
   >
   > She meant to come home and say it had got away from her. She cut the hound loose to run ahead with the news that she was coming. Then it was December.


**On finishing**

> Jarl Sigrun: We tell it as a hunt that failed. It did not fail. She went out to fetch a sick child one more thing to hope for, and she fetched it.

*Then: 260 coins.*

#### 3. The Physicians of Tal

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "The White Hart".*

**The offer**

> Archivist Lune: Six physicians of the Tal school, engaged in June. Paid off in June as well; there is a receipt. And then the same six, paid again, every month to December. For what, if they had already given their answer?
>
> They camped out on the Sunscar by the old temple road. Desert physicians will not sleep under a roof. See what they left.

**What the player does**

1. Find the physicians' camp on the Sunscar
2. Ask Sun-Speaker Isra in Tal Oasis about the six physicians

   > Sun-Speaker Isra: The six. Yes. My teacher was the youngest of them. She said the King never once asked whether the girl would live.
   >
   > He asked whether she was worse than yesterday. As if a life were only ever one day long, and you could keep it for ever if you never let the day change.
   >
   > His brother told him so. Taliesin, out on the Stone, in front of the child: you were never any good at letting go of things. I carried the cup that day. Nobody drank.


**On finishing**

> Sun-Speaker Isra: Take the letter-book to your Archivist. It is the only honest thing anybody was paid for in that whole year.

*Then: 320 coins.*

#### 4. The Wyrm's Heart

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "The Physicians of Tal".*

**The offer**

> Archivist Lune: One sword, to the King's own measure, from the Brimhold forges. Unpaid. And in the same week, the wages of forty of the King's guard, marked: not to be continued.
>
> He went down there in the autumn with forty men and came back with none, and never spoke of it. There is a road of black glass below Brimhold. Something of his will still be on it.

**What the player does**

1. Find the King's camp on the Obsidian Road
2. Ask Vorn the smith in Brimhold about the sword

   > Vorn Cinderfist: That pavilion. Aye. My master pitched it. The King sat in it three days afterwards, burned to the elbow, not speaking.
   >
   > The sword was good. Best thing this forge ever made. He put it in the wyrm's back and missed the heart by a hand, and forty men burned for that hand. Old Brannoch carried him out. Brannoch, whose wyrm it was.
   >
   > He never paid, and I keep the bill, and it is not for the gold. A man who will not settle a small debt has got a larger one somewhere that he cannot bear to look at.


**On finishing**

> Vorn Cinderfist: When you put that wyrm down, bring me the sword. I should like to write PAID on something before I die.

*Then: 420 coins.*

#### 5. The Blossom That Stayed

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "The Wyrm's Heart".*

**The offer**

> Archivist Lune: A gardener's bill. April. One day's work. No sum: the word gratis, and under it, in the King's own hand: I did not know that could be done.
>
> That is not what a man writes when he pays a bill. That is what a man writes when he has seen something. The gardeners of the Verdant Ruins keep Hesper's doings cut in stone. I should very much like to know what she did in April.

**What the player does**

1. Read the gardeners' stone in the Verdant Ruins
2. Tell Archivist Lune what Hesper did

   > Archivist Lune: She held a day. For a sick child, to look at a tree. And he was standing there.
   >
   > That is where he had it from. Not from any book in this building. From the kindest thing anyone did all year. He watched a gardener stop a morning, and he thought: then it can be done, and the only question is for how long.
   >
   > And she told him. As long as you can bear to. Oh, Hesper. You were talking to the one man in the kingdom who could bear it for ever.


**On finishing**

> Archivist Lune: I have stopped enjoying this, in case you were wondering. I go on because it is true.

*Then: 380 coins, cutscene "The Blossom That Stayed".*

#### 6. His Daybook

*Given by Castellan Odric, Aurelle, the Crown City.* *Opens: after "The Blossom That Stayed", it is known the King is alive.*

**The offer**

> Castellan Odric: Lune tells me you have been following the money. She would. There is a thing the money does not show.
>
> His study is off the keep stair. I shut it that night with everything as it lay. I have the key to that as well. I seem to have the key to everything in this city but the one that matters.
>
> He kept a daybook. I have never opened it. I find I would rather it were you.

**What the player does**

1. Read the King's daybook in his study, by the keep in Aurelle
2. Tell Castellan Odric what it says

   > Castellan Odric: Do not read it to me. Tell me one thing. Did he know what it would do to them?
   >
   > ...He did not think of them at all. That is what it says, is it not. He thought about her, and about an hour with nothing in it, and it never once crossed his mind that he was asking twelve people for everything they had.
   >
   > I served that man. I would have said yes as well. That is the part I cannot get round.


**On finishing**

> Castellan Odric: The blossom. The bell. The counting. He built it out of the best things anybody did for her that year. Leave the book where it lies. Somebody ought to shut that room, and this time I think it should be from the outside.

*Then: 600 coins, cutscene "His Daybook".*

---

## 4. The Two Ends of the Road

*Source: `data/story.gd` (VIGIL).*

#### 1. The Two Ends of the Road

*Given by Tam Ashby, The Road of Fires.* *Opens: after "What Maren Kept", before the year has turned.*

**The offer**

> Tam Ashby: You have found out who lights it. I can see it on you. No: do not tell me who. I have gone thirty years not knowing and I should like to get used to the idea slowly.
>
> Only take them a message, from the warden at the other end of the road. Thank you. That is all of it.
>
> Thirty years I have dug, and every morning I have thought: well, at least somebody is doing the other half.

**What the player does**

1. Carry Tam Ashby's thanks to whoever lights the fire

   > Elder Maren: A man who buries you. Every time. ...Oh. Oh, I never once thought. I only ever thought about the waking.
   >
   > Somebody had to do the other part, and I never asked who. Thirty years. He must have thought he was alone with it. So did I.
   >
   > Tell him the nurse says she is sorry she left him the worse half. And tell him the fires would have been easier, had I known that somebody was counting.

2. Bring her answer back to Tam Ashby

   > Tam Ashby: A nurse. Of course it was. Who else lights a fire for somebody and does not stay to be thanked.
   >
   > The worse half. No. You tell her: I only ever had to bury a knight. She had to look at one every morning, and say nothing.
   >
   > ...You need not actually tell her. It is a long road for a message, and I have a feeling she knows.


**On finishing**

> Tam Ashby: I have put a mark on my wall that is not a tally. It is only a mark. It is for her end of the road.

*Then: 300 coins.*

---

## 5. Epilogue: The Thaw

*Source: `data/questlines.gd` (EPILOGUE).*

#### 1. Twelve Bells

*Given by Castellan Odric, Aurelle, the Crown City.* *Opens: the year has turned.*

**The offer**

> Castellan Odric: You came up the stair and I knew before I saw your face. My knees told me. Thirty years, all at once. I had to sit down on the landing and laugh.
>
> It is January, my lady. I had forgotten January. Go and tell the towns. They held on for thirty years without knowing what for; let them see who it was.

**What the player does**

1. Tell Jarl Sigrun in Hrimhold that the winter is over

   > Jarl Sigrun: I know. I woke and the roof was dripping on my face, and I lay there and let it.
   >
   > You have something for me. ...A hound's lead. Cut through. She let him go on purpose, so that he could run ahead and say she was coming home.
   >
   > Thirty years late, dog. Thirty years. I am not weeping. It is the thaw. Everything in this hall is dripping.

2. Tell Sun-Speaker Isra in Tal Oasis

   > Sun-Speaker Isra: We had an evening. I stood on the Stone and watched the sun go down behind the dunes like a man lying down after work.
   >
   > I spoke to it, from habit. It did not answer. It is only the sun now. I find I prefer it.
   >
   > His circlet, from the chair of June. He set it down like a hat; he always did. I will keep it, and nobody will be crowned with it.

3. Return to Castellan Odric

**On finishing**

> Castellan Odric: Sigrun smiled? I will not repeat that; she would have me killed. Go on. There are towns below the ground as well, and I am told it has stopped being October down there.

*Then: 260 coins.*

#### 2. The Deep Roads Home

*Given by Castellan Odric, Aurelle, the Crown City.* *Opens: after "Twelve Bells".*

**The offer**

> Castellan Odric: Take the undercroft lift. Borik will pretend he never doubted you.
>
> And the Lorekeeper. Give her the ending for her book.

**What the player does**

1. Tell Thane Borik in Deepforge

   > Thane Borik: Twelve strokes at midnight and then nothing. I stood under the bell with my hand up, waiting for the thirteenth. The whole guild did.
   >
   > It did not come. We stood there like fools for a quarter of an hour. Then somebody laughed, and that was that.
   >
   > A brass washer, stamped a quarter past three. That is his mark, the old devil; he timed everything he ever mended. It goes in the new bell. I never doubted you, of course.

2. Give Lorekeeper Ysolde the ending for her book

   > Lorekeeper Ysolde: The ending. No, do not write it; tell it to me, and I shall write it. Your hand is bound to be appalling.
   >
   > ...A key. A chair from a nursery. He looked at her for one minute. Yes. That is how a thing like this ends: smaller than it began.
   >
   > I had a chapter called WHAT THE SERPENT ATE. It is now called WHOM GARRAN FED. There. Now it is a history and not a bestiary.

3. Tell Ashmother Kessa in Brimhold

**On finishing**

> Ashmother Kessa: Then Brimhold can let a hearth go cold now and again without dying of it. You have no idea what a luxury that is.

*Then: 270 coins.*

#### 3. The Last Lantern

*Given by Ashmother Kessa, Brimhold.* *Opens: after "The Deep Roads Home".*

**The offer**

> Ashmother Kessa: There is an old man at the bottom of the world who has not slept in years. Somebody should tell him he can.
>
> Take the stair. For once I think you might take it twice.

**What the player does**

1. Tell the Lamplighter at the Last Lantern

   > The Lamplighter: Sleep. They keep telling me I can sleep now. I have forgotten the way in.
   >
   > Do one thing for an old man first. Walk out on the black shore, past the last marker, and put out your light. All the way out. Stand there and count a hundred.
   >
   > If nothing looks back, then it is over, and I shall believe it.

2. Stand on the black shore without a light
3. Return to the Lamplighter

**On finishing**

> The Lamplighter: You stood there in the dark and nothing looked back. Then it is only dark. I can live with dark.
>
> He hands you the chisel. This time you take it, and cut one name under his.

*Then: 280 coins.*

#### 4. Above the Clouds

*Given by The Lamplighter, The Last Lantern.* *Opens: after "The Last Lantern".*

**The offer**

> The Lamplighter: Go up, now. All the way up. You have been down here long enough.
>
> There are people above the weather who have waited as long as I have.

**What the player does**

1. Tell Windwarden Aeris in Skyhaven

   > Windwarden Aeris: There was frost on the rail this morning. Frost. The children were licking it.
   >
   > A hawking glove, and one jess. Hers. I have had a hawk on my fist since the storm broke; did they tell you? She came down out of a clear sky and simply sat.
   >
   > A bird only goes when it is sure of somewhere to come back to. Well. One of them came back.

2. Tell Vael the Eclipse-Watcher at the Astral Court

   > Vael: I have closed the ledger. There is nothing left that wants counting. That is a strange thing for one of us to say.
   >
   > Her counting frame. Every bead pushed over to one side. So she had finished. In that chair, on that night, before any of it, she had already counted to the end, and she said yes anyway.
   >
   > I am going to move one bead back. Only one. For January.

3. Give Herald Seren your answer to his letter

**On finishing**

> Herald Seren: You read it. Then you know what he asked of us, and that we chose you for it. I am not asking forgiveness. I am telling you it was worth it.

*Then: 290 coins.*

#### 5. The Road Runs West

*Given by Herald Seren, The Astral Court.* *Opens: after "Above the Clouds".*

**The offer**

> Herald Seren: There is nothing left up here that needs a sword. That is the highest praise the Court has.
>
> Go home, knight. Wherever that turns out to be.

**What the player does**

1. Walk the Golden Vale, where the maps are true again
2. Tell Archivist Lune in Aurelle

   > Archivist Lune: Stop. Stand there. I want to look at you without the helm and write down what I see. I have been wrong about nearly everything else and I should like to get one thing right.
   >
   > ...Nineteen. It has been thirty years for every one of us and you are nineteen. I am older than you are. That is the most absurd thing in the whole archive.
   >
   > I have written the Long Year down, from the bell to the key. I have put your name on it as a source. It seemed more honest than putting it in the title.

3. Take the King's Road west

**On finishing**

> The road is whole. There are carts on it, and children, and nobody is counting how many come back.

*Then: 300 coins.*

#### 6. Smoke on the Moor, Again

*Given by Archivist Lune, Aurelle, the Crown City.* *Opens: after "The Road Runs West".*

**The offer**

> Archivist Lune: I have drawn the kingdom as it is now. It is the first honest map in thirty years. Take a copy west.
>
> And eat something. You look like a legend, which is to say, thin.

**What the player does**

1. Stop at the ramen stall on Rainmoor Road
2. Rest at the fire in Whisperwood
3. Come home to Brindlewick's square

**On finishing**

> The lanterns of Brindlewick are coming on. It is the prettiest hour, as someone once told you.

*Then: 310 coins.*

#### 7. The Chair by the First House

*Given by Old Corwin, Brindlewick.* *Opens: after "Smoke on the Moor, Again".*

**The offer**

> Old Corwin: So. It is done, and you are who she always said you were, and I owe a dead woman an apology for thirty years of rolling my eyes.
>
> She came back, you know. The morning it turned. Rode in from the east on a borrowed horse, sat down in her chair by the first house, and watched the sun come up. She did not get out of it.
>
> She left you the fire. Go and look at it.

**What the player does**

1. Stand by the empty chair at the first house in Brindlewick
2. Return to the fire where you first woke
3. Go back to Old Corwin

**On finishing**

> Old Corwin: It was lit. I know. That was me. Somebody ought to; you never know who is on the road.
>
> She lit it every night for thirty years, in case a knight should need somewhere to wake up. I can manage it of an evening.

*Then: 320 coins.*

#### 8. A Knight's Road

*Given by Old Corwin, Brindlewick.* *Opens: after "The Chair by the First House".*

**The offer**

> Old Corwin: There is no more work. I never thought I would say that to a knight. To a queen, I suppose. I shall go on saying knight; I am too old to learn.
>
> Sit at the square fire tonight. Let them look at you. Tomorrow the road will still be there, and for once it will go wherever you like, and you will remember having walked it.

**What the player does**

1. Sit at the fire in Brindlewick's square
2. Hear the fiddler's song

   > Fenn the Fiddler: Twelve verses, and for thirty years I only ever had the tune for six. Do you know why? Because the other six had not happened yet. That is my defence and I am keeping it.
   >
   > I had it wrong, besides. I thought it was a song about a knight who kills twelve beasts. It is a song about twelve people who would not let a child go, and the child who let them.
   >
   > Sit. I shall play it through. If I get your name wrong you may throw something.

3. Say goodnight to Old Corwin

**On finishing**

> Fenn plays the song through to the end. It has an ending now. He gets your name right, and makes it rhyme with something it should not.
>
> The year has turned. The road is open. Thank you for walking it.

*Then: 5000 coins.*

---

## 6. Cutscenes

*Source: `data/cutscenes.gd`. Painted stills with text shown a line at a time. In the order the Memories list keeps them.*

### The Dead Fire

*Plays at the start of a new game.*

*(picture 1 of 2: dead_fire_a)*

> Every night, for longer than she will say, an old woman has walked out to the meadow at dusk.
>
> She lays a fire. She lights it. She does not wait to see who it is for.
>
> She has waited before.

*(picture 2 of 2: dead_fire_b)*

> In the morning there is a knight beside it.
>
> A sword. A helm. No orders, and no name that comes when it is called.
>
> A road runs east. It seems to want walking.

### The Twelve Stones

*Plays on first entering The Twelve Stones.*

> Twelve stones on a hill, older than the road.
>
> A month is cut into each, and under the month a name, and under the name a date.
>
> It is the same date on all twelve.
>
> In the middle there is a socket for a thirteenth thing. It is empty, and it is the shape of nothing you have seen.

### The First Stone

*Plays on finishing "One Stone Lit".*

> One stone is lit.
>
> Somewhere a long way off, weather that has not changed in thirty years has changed.
>
> You remembered something, as the beast came apart. A face. A month.
>
> It did not feel like something you had been told. It felt like something you had been given back.

### Orrin's Lamp

*Plays when The Abyssal Eye is released.*

> January. An old man with a lamp takes you down a great many stairs to look at the dark.
>
> "Nothing to be afraid of," says Orrin. "It is only where the old year goes to be forgotten. Somebody has to watch it go."
>
> You ask him if it hurts, being forgotten.
>
> "I have always meant to find that out last," he says, and holds the lamp a little higher for you.

### Brannoch's Forge

*Plays when The Crimson Wyrm is released.*

> February. A forge. You are on the bellows and your arms are shaking.
>
> Brannoch draws the blade out white and lays it on the anvil. It is too long for you, and too heavy, and he knows it.
>
> "You will grow into it," he says.
>
> You tell him you will not have the time. He does not answer. He quenches it, and the steam fills the room, and when it clears he is not looking at you.

### Aelwyn's Hawk

*Plays when The Storm Herald is released.*

> March. The high stair, and a wind you can lean on. Aelwyn sets a hawk on your glove.
>
> It will not fly. You lift your arm; it grips harder.
>
> "She is not afraid of going," Aelwyn says. "A bird only goes when it is sure of somewhere to come back to."
>
> She puts her own hand under yours to steady it. The hawk goes.

### Hesper's Pear Tree

*Plays when The Rootmother is released.*

> April. The garden behind the nursery. Mother Hesper has cut the old pear tree back to a stump and is setting a slip of it in the ground.
>
> She planted the first one the day you were born. You ask why she cut it.
>
> "A thing is not wasted because it is cut," she says. "Hold that straight for me. Straighter."
>
> You press the earth down round it with your hands. She pretends not to see that you are tired.

### Garran's Table

*Plays when The World Eater is released.*

> May. The feast, and the whole hall at one table. Garran carves and will not sit down.
>
> He never sits. He fills your plate twice and you manage a third of it.
>
> "The trick of plenty," he tells you, "is to keep it moving. A full barn that never opens is only a slow famine."
>
> He takes what you could not eat down the table himself, to someone who can.

### Taliesin's Spear

*Plays when The Sun Tyrant is released.*

> June. Noon on the Coronation Stone, and your uncle will not let you put the spear down.
>
> Taliesin gave your father the crown and took the desert. He drills you until you cannot lift your arms, and then once more.
>
> "Better than I was," he says at last, which he has never said to anyone.
>
> "Your father was never any good at letting go of things. Somebody in this family had better be."

### Durra's Shoulders

*Plays when The Mountain Maw is released.*

> July. The deep workings. Durra carries you through them on her shoulders, as she did when you were six, and does not mention that you are nineteen.
>
> The lamps go by under you. The rock is warm.
>
> "A mountain is patient," she says, "because it knows it will be sand one day, and it does not mind."
>
> She sets you down at the lift. She stands there until it has taken you all the way up.

### Bryn's Wall

*Plays when The Last Titan is released.*

> August. The city wall at evening. Marshal Bryn walks you the whole length of it and names every tower.
>
> "A wall," he says, "is a promise that the people inside it will be the same people tomorrow."
>
> You say that nobody is.
>
> "No," says Bryn. "That is why it wants mending every year." He gives you his arm for the stairs down, and you take it.

### Numer's Count

*Plays when The Many-Handed is released.*

> September. You are in bed now, most days. Sister Numer, who taught you your numbers, sits beside it with her counting frame.
>
> You count together, out loud, how many days there are until the turn of the year.
>
> It is not very many. She does not pretend it is.
>
> "Counting a thing," she says, "is how you hold it without closing your hand."

### Tollan's Bell

*Plays when The Bell Keeper is released.*

> October. They carry you down to the bell, because you asked, and Old Tollan lets you ring the evening yourself.
>
> It takes both hands and most of what you have. Twelve.
>
> You ask him what would happen if it rang thirteen.
>
> He laughs. "There is no such hour, my lady. That is what makes the other twelve worth anything."

### Fenna's Hound

*Plays when The White Death is released.*

> November. First snow. From the window you watch Fenna ride out with her hound, after a white hart whose blood is said to cure what you have.
>
> She does not believe it either. She goes anyway.
>
> Weeks later the hound comes back alone. It lies down in the snow under your window.
>
> It is still there in the morning. It is still there every morning. You ask them to leave it be.

### Cassiel's Sword

*Plays when The Fallen Seraph is released.*

> December. You cannot kneel, so Cassiel does. He lays the flat of the sword on the blanket, where your shoulder is.
>
> "The year turns whether anyone is ready or not," he tells you. "I have always thought that was a mercy."
>
> On the last night your father asks him to hold it still. Cassiel says no.
>
> Your father asks again. Not as a king. Cassiel looks at you for a long time. Then he says yes.

### The Household

*Plays on finishing "Names Under the Stones".*

> One page of the palace rolls, in a book that does not leave its room.
>
> THE KEEPERS OF THE MONTHS, BEING THE HOUSEHOLD OF THE KING.
>
> A lamplighter. A smith. A falconer. A gardener. A steward. The King's own brother. A miner. A marshal. A woman who counted the linen. A bell-ringer. A huntress. A knight.
>
> Twelve names. You have read three of them already, cut into stone, under the months that three beasts were holding.
>
> You find that you know some of their faces.

### Ten Thousand Fires

*Plays on first entering The Road of Fires.*

> A road nobody uses. Beside it a fire-pit, cold. Beside the fire-pit, a stone.
>
> Then another. Then another.
>
> They go on past where the road bends, and past where the eye gives up.
>
> A man is sitting among them. He looks at your helm for a long time, the way you look at a thing you have buried.

### The Postern

*Plays on finishing "The Postern".*

> The door at the end of the road is locked from the inside.
>
> It opens anyway. The Castellan has been standing behind it since the watch-horn sounded.
>
> "Ten thousand," he says. "I was told there was one grave. I was told there was a grave."
>
> "There is something under this city that I was ordered never to speak of. I find I am going to speak of it."

### The Pear Tree

*Plays on first entering The Princess's Garden.*

> It has been April in this garden for thirty years.
>
> The pear tree has never been pruned and has never stopped flowering. The grass is to your waist.
>
> There is a bench under the tree, and on the bench a wooden sword, small enough for a child.
>
> You know the weight of it before you pick it up.

### One Stroke Too Many

*Plays on finishing "Numer's Account".*

*(picture 1 of 4: stroke_bed)*

> The last night of December. A girl of nineteen, in the armour she asked to be dressed in.
>
> "I will meet it standing," she had said. She could not stand.

*(picture 2 of 4: stroke_bell)*

> At midnight the King should have gone down under the city and turned the year.
>
> He sent word to the bell instead. Strike twelve, he said. And then strike once more.

*(picture 3 of 4: stroke_twelve)*

> Eleven people who loved her stood where he asked them to stand, and a twelfth was held where she stood, out in the snow, unasked. They held on.
>
> The first of them said no. The King asked again, as a father, and he said yes.
>
> A month is not meant to be held. It is meant to be handed on.

*(picture 4 of 4: stroke_empty)*

> At the thirteenth stroke the bed was empty.
>
> Her nurse was the only one looking.
>
> Nobody told the King. He had already gone down, to sit beside the clock and not turn it.

### Twelve Lit

*Plays on finishing "The Empty Socket".*

> Twelve stones, lit. From the city, at night, it looks like a town on the hill.
>
> A whole year standing in a ring: January to December, each of them handed on at last.
>
> And in the middle the socket, dark, cut for a key.
>
> There was always one thing more that turned.

### The Stair

*Plays on first entering The King's Undercroft.*

> Under the city every clock says a little before midnight.
>
> They have said it for thirty years.
>
> The Castellan comes as far as the first landing. He is forty-nine, and has stood one watch since he was nineteen. He would like it noted that he came.
>
> "Whatever he says to you," Odric tells you, "he is not saying it to you."

### The Hollow King

*Plays on first entering The Hollow Throne.*

*(picture 1 of 2: hollow_king)*

> A small room. A chair. A man with his hand on a key.
>
> He does not look up.
>
> "Is she still asleep?" he says. "Do not wake her. If she sleeps through midnight she will be well."

*(picture 2 of 2: helm_off)*

> You take off the helm.
>
> It is the first time in thirty years, and ten thousand nine hundred and fifty-seven fires.
>
> He is looking straight at you. He is looking at a bed, upstairs, thirty years ago.
>
> "You must not be here," says the King. "I gave orders."

### The Keepers' Hall

*Plays on first entering The Keepers' Hall.*

> A long room under the keep. Twelve stone chairs in the order of the year, and a thirteenth at the head, pushed back as if somebody rose in a hurry.
>
> They were asked here, one at a time, on the last night of December.
>
> Sister Numer sat at the foot of the table and wrote down what each of them said. She set every answer at its own place, like a reckoning.
>
> Nobody has been in to clear.

### The Blossom That Stayed

*Plays on finishing "The Blossom That Stayed".*

> April, the last one. You were too ill to come down and see the pear tree in flower, and you minded, more than you said.
>
> So Mother Hesper held the day. From one dawn to the next it was the same morning in that garden. Not a petal fell.
>
> They carried you down. You looked until you had looked your fill. Then she let it go, the way you let go of a breath, and the blossom came down all at once like snow.
>
> Your father was standing by the wall. He was not looking at the tree. He asked her, very quietly, how long a day could be held.

### His Daybook

*Plays on finishing "His Daybook".*

> A man at a desk, late, with one candle, writing in a book and crossing nothing out.
>
> He has a held morning. He has a number of days, counted aloud in the next room. He has an hour that a bell-ringer swears does not exist.
>
> He turns the little portrait on the desk so that it faces him.
>
> If the year does not end, he writes, then neither does she.

### The Key

*Plays when the Hollow King is beaten.*

> The frost breaks.
>
> He lifts his head. It takes him a moment. It takes him thirty years.
>
> "Ysmay," he says.
>
> "If I turn it, you die. That was the whole of it. That was all I ever thought."
>
> His hand is still on the key. He holds it out to you.

### The Key Turns

*Plays the choice: turn the key.*

*(picture 1 of 3: turn_clocks)*

> You turn it.
>
> Every clock under the city strikes midnight at once, and then goes on.
>
> Thirty winters go by in a breath.
>
> Your father has a minute, perhaps. He spends all of it looking at you.

*(picture 2 of 3: turn_chair)*

> An old woman who swore she was too old to walk back rides west that same day, on a borrowed horse, to a meadow outside Brindlewick.
>
> She lays one more fire, out of habit, and watches it burn down into morning. It is the first morning she has seen in thirty years.
>
> She is very tired. She has earned it. She sits back in her chair by the first house.
>
> She does not need to light it again.

*(picture 3 of 3: turn_morning)*

> You do not die.
>
> Whatever was going to kill you ran out of nights to do it in a long time ago.
>
> You climb the stair into January.

### The Frost Closes

*Plays the choice: leave it.*

*(picture 1 of 2: hold_frost)*

> You put your hand over his, and you do not turn it.
>
> The frost closes. It is very quiet. It is always a little before midnight.
>
> You understand him now. That is the worst of it.

*(picture 2 of 2: dead_fire_a)*

> A long way west, some nights after, an old woman who swore she was too old to walk back walks out to a meadow at dusk, and lays a fire.
>
> In case.

### The Thaw

*Plays on first entering Aurelle, the Crown City.*

> It is January everywhere.
>
> In Hrimhold the eaves are dripping. Nobody there under forty has heard that sound before.
>
> There is a great deal of kingdom to tell.

### A Knight's Road

*Plays when the epilogue is finished.*

> The meadow, at dusk. Old Corwin is laying a fire. He is doing it wrong, and he knows you are watching, and he does not hurry.
>
> "Somebody ought to," he says, without turning round. "You never know who is on the road."
>
> You sit down by it. For the first time in thirty years, and ten thousand nine hundred and fifty-seven fires, you are not here to wake up. You are only warm.
>
> In the morning there will be a road. It goes east. It also goes anywhere else you like.

---

## 7. The twelve Keepers and the King

*Source: `data/story.gd` (KEEPERS), `src/bosses/moves/hollow_king.gd`, `src/main.gd`.*

| Boss | Was | Month | Kept | Says at half health | Says as it is released |
|---|---|---|---|---|---|
| The Abyssal Eye | Orrin the Watcher | January | the dark of the year | "Do not look. I will look. Do not look." | "...I can stop looking now." |
| The Crimson Wyrm | Brannoch Hearthwarden | February | the fires of winter | "Keep it lit. Keep it lit for her." | "Bank the fire, somebody. Let it go down." |
| The Storm Herald | Aelwyn the Herald | March | the winds | "No word. No word from anywhere." | "There. The wind has changed." |
| The Rootmother | Mother Hesper | April | everything planted | "Let me out. Let me out." | "Let it up. Let it all come up." |
| The World Eater | Garran the Provider | May | the granaries | "Eat. Please. There is plenty. Eat." | "Has everyone eaten? ...Good. Good." |
| The Sun Tyrant | Taliesin of Tal | June | the long light | "It is still noon. Look. It is still noon." | "Ah. Evening. I had forgotten evening." |
| The Mountain Maw | Durra Stonewife | July | what is under the ground | "I am holding still. I am holding still." | "Set me down. I have carried it far enough." |
| The Last Titan | Marshal Bryn | August | the walls | "Hold the wall. Hold. Hold." | "Stand down the watch." |
| The Many-Handed | Sister Numer | September | the count | "...nine hundred and fifty-six. Nine hundred and fifty-six. Nine hundred and..." | "...and one. That is all of them." |
| The Bell Keeper | Old Tollan | October | the hours | "Thirteen. Thirteen. It is always thirteen." | "Twelve. Only twelve. Thank you." |
| The White Death | Fenna the Huntmistress | November | the hunt and the first snow | "Where is the hart? Where is the hart?" | "Good dog. Home, now." |
| The Fallen Seraph | Cassiel, First of the Keepers | December | the turning itself | "Do not hesitate. I asked for someone who would not." | "You did not hesitate. Oh, child." |

*Until the names are read at the end of Act I, the last line is shown as "A voice, a person's voice". Afterwards it has the Keeper's name on it.*

### The Hollow King, during his fight

*He says one of these, at random, as each attack begins.*

- **pendulum**: "Hush. Hush, now."  /  "Who is that? It is very late."  /  "Mind the clock. Do not touch the clock."
- **minute hand**: "It is not midnight yet."  /  "A little longer. Only a little."  /  "There is time. There is all the time there is."
- **falling sand**: "She has not finished her supper."  /  "One more day. I asked for one."  /  "It was not meant to run out."
- **held breath**: "Quietly. You will wake her."  /  "She is only sleeping."  /  "Shut the door. There is a draught on the child."
- **echoes**: "I know that armour."  /  "...Maren did those buckles."  /  "No. No, you are in the bed. I am looking straight at you."

### The choice

> The key is warm from his hand. It has not been turned in thirty years.
>
> If it turns, the year turns: for him, for the kingdom, for everyone who was held. And for you.
>
> You have stood here before, and stayed. It was not a failure. It was only not an ending. He has been holding the key out to you ever since.
>
> You have read his daybook. You know how he came to this: out of a held morning, and a child's question about a bell, and the counting of days. Out of every kind thing anybody did for you that year.

**The two answers**

- "Turn the key."
- "Leave it. Stay in the hour with him."

*"You have stood here before" is only shown after choosing to leave it once; the daybook line only after finishing Everything He Tried. Turning the key plays "The Key Turns" and begins the epilogue; leaving it plays "The Frost Closes" and returns to the title.*

---

## 8. Things that can be read, looked at or listened to

*Source: `data/story.gd` (READS). Where a thing has more than one text, the first whose condition holds is shown; the last is what it says to begin with.*

### First Fire  (Greenhollow Meadow)

*At first:*

> A fire-pit, older than it looks. The stones are black right through.
>
> Somebody has swept the ash out, not long ago, and laid the kindling small and dry, the way you would for someone who might be cold when they woke.

*When `quest:year_10:done`:*

> Thirty years of fires in one pit. Ten thousand nine hundred and fifty-seven of them.
>
> You find the place beside it where the grass does not grow, the width of an old woman kneeling. You try to imagine her knees.

*When `flag:maren_east`:*

> The fire-pit in the meadow. It has been stacked badly, by somebody who has watched it done right for thirty years from a window and never once paid attention.
>
> It is burning well all the same.

*When `flag:year_turned`:*

> Corwin's fire. He has got better at it. Do not tell him.
>
> The stones of the pit are black right through. There is room on the grass beside it for one person to sit, worn there by one person sitting.

### Socket  (The Twelve Stones)

*At first:*

> A flat stone with a hole cut in it, a hand deep. Thirty years of rain have never filled it.

*When `released:12`:*

> All twelve stones are lit, and the socket in the middle of them is dark. It is cut for a key: a round bow, a long shank, two wards.

*When `flag:year_turned`:*

> The key is in the socket. Nobody carried it up here. It is turned as far as it will go, and warm.

### Lunes Notebook  (The Twelve Stones)

*At first:*

> A camp stool and a shuttered lantern, by the path. Somebody comes up here at night and sits.
>
> In the grass beside it there is a notebook, held open under a stone. ONE LIT. I AM NOT IMAGINING IT. I HAVE CHECKED WHETHER I AM IMAGINING IT.

*When `released:4`:*

> Lune's notebook, under its stone. FOUR.
>
> I HAVE STOPPED WRITING 'BEASTS' IN THESE NOTES. IT TOOK ME A WEEK TO NOTICE THAT I HAD.

*When `released:8`:*

> Lune's notebook, under its stone. EIGHT. I CAN READ BY THEM NOW.
>
> I WISH I COULD NOT READ WHAT THEY SAY.

*When `released:12`:*

> Lune's notebook, under its stone. TWELVE. IT LOOKS LIKE A TOWN FROM MY WINDOW.
>
> THE SOCKET IS STILL DARK. I KNOW WHAT GOES IN IT. I HAVE KNOWN FOR A YEAR AND NOT WRITTEN IT DOWN, WHICH IS NOT LIKE ME.

*When `flag:year_turned`:*

> The camp stool is gone. She has left the notebook under its stone, open at the last page.
>
> THE FIRST OF JANUARY. NOTHING TO REPORT. And then, underlined twice: NOTHING TO REPORT.

### Kings Stone  (The Twelve Stones)

*Always:*

> A thirteenth stone, new, not yet weathered, set a little apart from the ring. ALDEMAR.
>
> Under the name somebody has cut, carefully: HE COULD NOT PUT A THING DOWN.
>
> And under that, smaller, cut by somebody who talks too much, on behalf of a friend: NO MORE COULD SHE. SHE SAID TO SAY SO.

### Newest Stone  (The Road of Fires)

*At first:*

> The newest stone. This month's moss and no more.
>
> The fire-pit beside it is warm. It is always warm.

*When `flag:year_turned`:*

> The last stone. There is a season's moss on it now. Nobody has had to put up another.

### First Stone  (The Road of Fires)

*At first:*

> The first stone, under the city wall. It is bigger than the rest, and somebody cut a year on it, with care, as you would for a stranger you were sorry for.
>
> The next stone has the same year. And the next. By the tenth they had stopped cutting the year.

*When `flag:king_lives`:*

> The first stone, under the postern wall. Somebody cut a year on it, with care.
>
> From up on the wall a nineteen-year-old in a guard's coat could have watched a warden dig here. He would have had to choose not to ask.

### Stone Year Two  (The Road of Fires)

*Always:*

> A stone like the others, except that somebody has scratched a question on it with a knife: WHO ARE YOU
>
> The stone after it says: WHO ARE YOU. The one after that says nothing. He had stopped asking by the second year.

### Stone Named  (The Road of Fires)

*At first:*

> One stone has a name on it. It has been cut, and then scratched out, and cut again, and scratched out. Underneath, small: I AM SORRY. I DO NOT KNOW IT.

*When `flag:year_turned`:*

> The stone with the name scratched out. Somebody has cut a new one under it, deep, and got it right this time.

### Tam Tally  (The Road of Fires)

*At first:*

> Tally marks, in fives, from the floor to the rafters, on every wall, and begun again smaller in the gaps.
>
> In one corner there is a second tally, much shorter. It is headed: TIMES I NEARLY SAID SOMETHING.

*When `flag:vigil_done`:*

> Tally marks, in fives, from the floor to the rafters. And by the door, at the height of a man's heart, one mark that is not part of any five. It has been cut deep, and then rubbed smooth with a thumb.

*When `flag:year_turned`:*

> The tally on the wall of the hut. The last five-bar gate is one stroke short, and has stayed one stroke short.

### Lit Pit  (The Road of Fires)

*At first:*

> The fire you laid. It is still burning. Nobody is feeding it.
>
> Every other fire on this road was lit for you. This is the first one you have ever left behind.

*When `flag:year_turned`:*

> The fire you laid on the Road of Fires. It has burned down to a good bed of embers, the way a fire is supposed to.

### Nursery Window  (The Princess's Garden)

*Always:*

> Through the nursery window: a narrow bed, made. A stand for armour, empty. A shelf of wooden animals, in order of size.
>
> There is a pale square on the floor beside the bed where a chair stood for a long time. The chair is gone.

### Hound Place  (The Princess's Garden)

*At first:*

> Under the nursery window the grass is worn down to bare earth in the shape of a large dog. There is a large dog in it: grey, very old, asleep.
>
> He opens one eye at you. He does not get up. His tail moves once against the ground, and then he goes back to waiting.

*When `flag:boss_white_death`:*

> The worn place under the nursery window is empty. The earth is still warm.
>
> There are tracks going out through the garden gate: a big dog's, old, unhurried, heading north.

*When `flag:year_turned`:*

> The worn place under the nursery window has grassed over. In Hrimhold, they say, there is an old hound asleep by the Jarl's fire, and nobody dares to move him.

### Toy Horse  (The Princess's Garden)

*Always:*

> A wooden horse on wheels, gone grey with weather. One wheel has been mended with a brass washer, the kind they use on a bell-rope.
>
> Whoever mended it stamped the washer with the hour it was done. It says a quarter past three.

### Bench  (The Princess's Garden)

*At first:*

> A child's wooden sword, left on the bench where it was put down. The grip is worn to the shape of a small hand.
>
> Your own hand has closed on it before you have decided to pick it up. It fits. You put it back exactly where it was.

*When `flag:year_turned`:*

> The bench under the pear tree, with blossom on it. The little sword is where you left it. You find you can leave it there now.

### Pear Bark  (The Princess's Garden)

*At first:*

> Letters cut in the bark. Low down, where a child could reach: Y. Much higher, in a bigger hand: A.

*When `flag:maren_east`:*

> Letters cut in the bark. Low down, where a child could reach: Y. Much higher, in a bigger hand: A.
>
> Beside them, quite new, and not cut well: M. She has been busy with a kitchen knife.

*When `flag:year_turned`:*

> Y, and A, and M, cut in the bark. And under them now a fourth letter, new, by somebody who talks too much: C.

### Garden Wall  (The Princess's Garden)

*Always:*

> A ladder of marks on the garden wall, one above the next, each with a date beside it: a child's height, year by year. The dates are all the first of January.
>
> There are nineteen dates and then a bare wall. Somebody has kept the ivy off the place where the twentieth would go.

### Clock 1  (The King's Undercroft)

*At first:*

> A longcase clock, its door hanging open. It says a little before midnight.
>
> So does the next one. So, you find, do all of them.

*When `flag:year_turned`:*

> It is ticking. It is thirty years wrong and it does not care.

### Clock 2  (The King's Undercroft)

*At first:*

> Under the tick that is not there you can hear a man's voice, a long way down.
>
> "...not yet. Not yet, sweetheart. It is not morning. Go back to sleep."

*When `flag:year_turned`:*

> It is ticking. They are all ticking, each a little out with the next, like a room full of people breathing.

### Clock 3  (The King's Undercroft)

*At first:*

> The voice again, patient, the voice of a man reading to a child who is nearly off.
>
> "...and when you are well we shall ride out to the Ring, and I will show you where the year is kept. I promised you that. I have not forgotten. I do not forget things."

*When `flag:year_turned`:*

> Ticking. You stand and listen to a whole minute go by, start to finish. It is the most extraordinary thing.

### Clock 4  (The King's Undercroft)

*At first:*

> "...they all said yes, in the end. Even Cassiel. Do you hear? That is how much they love you. Nobody is going anywhere."
>
> A pause, as if for an answer. Then, satisfied: "No. Quite right. Nobody."

*When `flag:year_turned`:*

> Ticking. This one strikes the quarters. It has thirty years of them saved up and seems to mean to get through them all.

### Clock 5  (The King's Undercroft)

*At first:*

> "...Maren? Is that Maren on the stair? Tell her the child is sleeping. Tell her not to come in; she will only wake her."
>
> It is not Maren on the stair. It is you. He does not seem to know the difference, and that is the first time today you have wanted to sit down.

*When `flag:year_turned`:*

> Ticking. Somebody has wound it. There is only one person down here who could have, and he was a guardsman once, and good with his hands.

### Hourglass  (The King's Undercroft)

*At first:*

> An hourglass taller than you are. The sand has stopped in the neck, mid-fall, every grain exactly where it was when the bell rang.
>
> If you put your ear to the glass you can hear it not landing.

*When `flag:year_turned`:*

> The great hourglass has run out. The top is empty. Somebody will have to turn it over, and for the first time in thirty years that is nobody's tragedy.

### Supper Tray  (The King's Undercroft)

*At first:*

> A supper tray on the floor outside the door. Two bowls. Both full, both frozen solid.
>
> Odric must have carried it down, that first night, before he barred the door. Supper for two. He was nineteen; he had been told there was a child in there.

*When `flag:year_turned`:*

> The tray is gone. Somebody has finally washed the bowls.

### Hart Cairn  (Rime Fields)

*Always:*

> A cairn with a rack of antlers set on top: the northern mark for the place a hart was taken. The antlers are white.
>
> There is no arrow-scar on the skull. Whoever built this found the white hart, and stood here at twenty paces, and did not shoot.
>
> Under the top stone is a hound's lead, coiled. The leather has been cut through with a knife. The hound was let go on purpose.

### Physic Case  (The Sunscar)

*Always:*

> A ring of tent-pegs fused into the glass of the Sunscar, and a physician's case, lead-lined, still shut. Inside: instruments, never used, and a letter-book.
>
> JUNE. We have told the King there is nothing to be done. He thanked us and doubled the fee.
>
> JULY. He asks only that we say, each morning, that she is no worse than yesterday. Each morning it is true. We say it.
>
> DECEMBER. We are ashamed of the money. We stay for the girl, who has begun asking us the questions he will not.

### Kings Camp  (The Obsidian Road)

*Always:*

> The frame of a campaign pavilion, burned to its poles. The royal arms can still be made out on a scrap of the valance. Beside it a row of spear-butts stands in the glass, where a guard grounded arms and went on down.
>
> On the camp table, under the ash, a letter, begun and not sent:
>
> Maren. Tell her I have only gone to see about a sword. Do not tell her wh

### Gardeners Stone  (The Verdant Ruins)

*Always:*

> A stone the gardeners cut, half under the leaves, in the plain letters of people who were not scholars.
>
> IN THE APRIL OF THE LAST YEAR THE KING'S CHILD COULD NOT COME DOWN TO SEE THE PEAR IN BLOSSOM, AND WAS SORRY FOR IT. SO THE MOTHER HELD THE DAY. FROM ONE DAWN TO THE NEXT IT WAS THE SAME MORNING IN THAT GARDEN AND NO PETAL FELL, UNTIL THE CHILD HAD BEEN CARRIED DOWN AND HAD LOOKED HER FILL.
>
> THEN THE MOTHER LET IT GO, AS A THING MUST BE LET GO. THE KING STOOD BY. HE ASKED HER HOW LONG A DAY COULD BE HELD. SHE SAID: AS LONG AS YOU CAN BEAR TO, AND NOT ONE MOMENT AFTER.

### Kings Daybook  (Aurelle, the Crown City)

*Always:*

> The King's study, off the keep stair. Dust, a cold grate, a small portrait turned to face the chair. His daybook is open on the desk, in a hand that gets worse as the year goes on.
>
> APRIL. H. held the blossom a whole day for her. She laughed. I had forgotten the sound. Is it only days that can be held?
>
> JUNE. The physicians say what physicians say. T. says let go. He would; he never had anything he could not bear to put down. SEPTEMBER. Numer counts with her, aloud. I cannot be in the room.
>
> OCTOBER. She asked Tollan what would happen if the bell rang thirteen. He said there is no such hour. I have been awake all night with that. Where there is no hour, nothing can happen in it.
>
> NOVEMBER. F. is not back. DECEMBER. Cassiel knighted her today. She could not stand, so he knelt.
>
> The last entry has no date. One line, very neat, the hand of a man who has stopped arguing with himself: If the year does not end, then neither does she. I shall ask them tonight. They will say yes. They love her.

### Numers Desk  (The Keepers' Hall)

*Always:*

> The foot of the long table. A writing slope, an inkwell gone dry, a pen worn down on one side. This was Sister Numer's place.
>
> She has headed the page: THE LAST NIGHT OF DECEMBER. THE KING HAS ASKED EACH KEEPER, IN THE ORDER OF THE YEAR, TO HOLD THEIR MONTH WHERE IT STANDS. I SET DOWN WHAT EACH REPLIED.
>
> The answers are not on this page. She wrote each one on a slip and set it at that Keeper's place, as she would have set out a reckoning.

### Seat Abyssal Eye  (The Keepers' Hall)

*Always:*

> The chair of January. On the seat, a dark-lantern, shuttered.
>
> Numer's slip: ORRIN. He said: I have watched worse things than this go by. Yes.

### Seat Crimson Wyrm  (The Keepers' Hall)

*Always:*

> The chair of February. On the seat, a smith's glove with the palm burned through.
>
> Numer's slip: BRANNOCH. He said: He owes me for a sword and forty men. ...Yes. For her. Write that down: for her, not for him.

### Seat Storm Herald  (The Keepers' Hall)

*Always:*

> The chair of March. A hawking glove, and one jess.
>
> Numer's slip: AELWYN. She asked whether the child had been told. She had not. She said: Then yes, and may we be forgiven.

### Seat Rootmother  (The Keepers' Hall)

*Always:*

> The chair of April. A pruning knife, and a twist of raffia.
>
> Numer's slip: HESPER. She did not speak for some time. Then: I showed him how. It is mine to carry. Yes.

### Seat World Eater  (The Keepers' Hall)

*Always:*

> The chair of May. A carving fork, laid very straight.
>
> Numer's slip: GARRAN. He asked: Will she eat, if there is more time? The King said she would. He said: Then yes.

### Seat Sun Tyrant  (The Keepers' Hall)

*Always:*

> The chair of June. A plain circlet, set down on the seat the way you would set down a hat.
>
> Numer's slip: TALIESIN. He said: Brother, you fool. (I have written what he said.) Then he said yes.

### Seat Mountain Maw  (The Keepers' Hall)

*Always:*

> The chair of July. A miner's candle-spike, driven a finger deep into the stone of the arm.
>
> Numer's slip: DURRA. She said: I can hold a thing still. I have held up roofs. Yes.

### Seat Last Titan  (The Keepers' Hall)

*Always:*

> The chair of August. A ring of gate keys, each one tagged in a neat hand.
>
> Numer's slip: BRYN. He asked: Is it an order? The King said that it was. He said: Then it is not for me to say yes or no.

### Seat Thousand Handed  (The Keepers' Hall)

*Always:*

> The chair of September. A counting frame, with every bead pushed over to one side.
>
> The slip here is in the first person. FOR MYSELF I SAID: I have counted the days she has left, and I do not like the number. Yes.

### Seat Bell Keeper  (The Keepers' Hall)

*Always:*

> The chair of October. A leather striker's pad, and a brass washer.
>
> Numer's slip: TOLLAN. He wept. He said: there is no such hour. The King said: then make one. He went down to the bell.

### Seat White Death  (The Keepers' Hall)

*Always:*

> The chair of November. It is the only one with dust on the seat as well as the back. Nothing was left on it. Nobody sat in it that night.
>
> Numer's slip: FENNA. Not in the room; not yet back from the north. The King said: her month is held where she stands, whether she says so or not. I have set that down because I do not think it was right.

### Seat Fallen Seraph  (The Keepers' Hall)

*Always:*

> The chair of December. A sword, laid flat across the arms, with the point toward the head of the table.
>
> Numer's slip: CASSIEL. He said: No.
>
> There is a space on the slip the width of a hand. Then: He asked again. Not as the King. Cassiel has agreed.

### Seat King  (The Keepers' Hall)

*At first:*

> The thirteenth chair, at the head of the table. It has been pushed back hard enough to mark the floor.
>
> There is no slip at this place. There is the last of Numer's pages, and under her writing, in a bigger hand, pressed nearly through the paper: I will not turn it. A. R.
>
> And crowded in at the very foot, where her ink was running out: The child is not in the bed. Nobody has told him.

*When `flag:year_turned`:*

> The thirteenth chair. Somebody has pushed it in. The floor still shows where it was.

### Left Abyssal Eye  (the lair of The Abyssal Eye, once it is released)

*Always:*

> Where the Eye hung there is a dark-lantern on the stone, shutter open, wick trimmed, burning.
>
> He left it lit for whoever came after.

### Left Crimson Wyrm  (the lair of The Crimson Wyrm, once it is released)

*Always:*

> A smith's hammer, the haft burned away, lying in a ring of floor that is merely warm.
>
> It is the first merely warm thing you have found under Brimhold.

### Left Storm Herald  (the lair of The Storm Herald, once it is released)

*Always:*

> One long grey feather, and a herald's badge. The wind has left both exactly where they fell.
>
> There is no wind. You had not noticed it stop.

### Left Rootmother  (the lair of The Rootmother, once it is released)

*Always:*

> A trowel, worn thin as a leaf.
>
> Beside it a single pear seedling has come up between the flagstones. It was not there an hour ago.

### Left World Eater  (the lair of The World Eater, once it is released)

*Always:*

> A steward's ring of keys, to granaries that are all, now, unlocked. And a ladle.
>
> The ladle has been set down the right way up, so as not to drip.

### Left Sun Tyrant  (the lair of The Sun Tyrant, once it is released)

*Always:*

> A spear-shaft without a head, driven upright into the temple floor.
>
> It casts a shadow. You watch the shadow for a while. It is moving.

### Left Mountain Maw  (the lair of The Mountain Maw, once it is released)

*Always:*

> A miner's pick with a haft as thick as your leg. Nobody else could have swung it.
>
> It has been set down neatly against the wall, the way you set a tool down at the end of a shift.

### Left Last Titan  (the lair of The Last Titan, once it is released)

*Always:*

> A marshal's whistle on a broken chain.
>
> And every stone of the Bastion, lying still, exactly where it fell: a wall, at last, with nothing to keep in.

### Left Thousand Handed  (the lair of The Many-Handed, once it is released)

*Always:*

> A counting frame small enough for one hand. Every bead is pushed over to the right.
>
> On the floor beside it, in chalk, somebody has made one last stroke, and underlined it.

### Left Bell Keeper  (the lair of The Bell Keeper, once it is released)

*Always:*

> A grip of worn leather from a bell-rope, the shape of two hands.
>
> The great bell hangs still above it. You could ring it. You do not. It is not the hour.

### Left White Death  (the lair of The White Death, once it is released)

*Always:*

> A hunting horn, green with age, and in the frost beside it the print of one bare human foot.
>
> The frost is melting from the edges of the print inward.

### Left Fallen Seraph  (the lair of The Fallen Seraph, once it is released)

*Always:*

> A plain sword, laid flat, with the point toward the door. Six feathers. There is no blood on any of them.
>
> It is the sword that knighted you. You know it the way you know your own hand.

### Year Clock  (The Hollow Throne)

*Always:*

> The Year-Clock. It is going. It says a little after midnight, and then, while you watch, a little more.
>
> The key is in it, turned. It is cool now.
>
> Every monarch of this kingdom has come down here once a year, at midnight, alone, and turned it. Next December that will be you. You find that you do not mind. It is only a key.

### Nursery Chair  (The Hollow Throne)

*Always:*

> The chair from the nursery. Plain wood. The seat is worn pale where somebody sat in it for thirty years, and before that, beside a small bed, for nineteen.
>
> Somebody ought to carry it back upstairs. You pick it up. It is not heavy. It only ever looked heavy.

### Wall Of Names  (Hrimhold)

*At first:*

> The wall of names: everyone the White Death has taken, cut in rows, thirty years of them.
>
> Near the top, older than the rest, and weathered: FENNA, HUNTMISTRESS. LOST TO THE SNOW. It is the first name on the wall.

*When `flag:boss_white_death`:*

> The wall of names. Near the top, older than the rest: FENNA, HUNTMISTRESS. LOST TO THE SNOW.
>
> Under it there is a new line, cut with a Jarl's own knife, not well: CAME HOME.

### Coronation Stone  (Tal Oasis)

*At first:*

> The Coronation Stone of Tal. It is hot enough to blister. Two footprints are worn into the top where kings have stood.
>
> Beside them is a second pair, smaller and much newer, scuffed and scuffed again: somebody was drilled here with a spear at noon until they could not stand.

*When `flag:boss_sun_tyrant`:*

> The Coronation Stone of Tal. It is cool to the touch. It is evening, and the Stone is cool, and somebody has left a cup of water on it for nobody in particular.

### Bell Mould  (Deepforge Hold)

*At first:*

> The mould of the great bell, kept by the Bellfounders. There is a flaw in the lip, the width of a hair.
>
> A founder's note is pinned to it: KNOWN. T. SAYS A BELL THAT CANNOT CRACK CANNOT RING TRUE.

*When `flag:boss_bell_keeper`:*

> The mould of the great bell. The founder's note is still pinned to it: KNOWN. T. SAYS A BELL THAT CANNOT CRACK CANNOT RING TRUE.
>
> Under it, new, in a Thane's square hand: HE WAS RIGHT. RECASTING ANYWAY. B.

### Mews  (Skyhaven)

*At first:*

> The old mews on the high stair. One perch, one hood, a block worn smooth by thirty years of nothing standing on it.
>
> A card is tacked to the wall in a child's writing: MOTHER SAYS SHE IS OUT WITH THE WIND AND WILL BE BACK.

*When `flag:boss_storm_herald`:*

> The old mews. There is a hawk on the perch. She has not been hooded and does not seem to need it. She looks at you the way you look at a door you came in by.
>
> The card is still on the wall. Somebody has added, in a grown hand, under the child's: SHE IS BACK.

### Hymn Board  (The Astral Court)

*At first:*

> The hymn board of the Court. The first note of a hymn is chalked up. The rest has been written and rubbed out so many times that the slate has gone grey.
>
> They cannot remember the second note. It was his to give.

*When `flag:boss_fallen_seraph`:*

> The hymn board of the Court. Somebody has chalked up a second note after the first. It is the right one. You do not know how you know that.

### The Bill  (Brimhold)

*At first:*

> Nailed over the forge, brown with thirty years of smoke: TO HIS MAJESTY. ONE SWORD, TO HIS OWN MEASURE. Unpaid.
>
> Under it, in a different hand: AND FORTY MEN, WHICH ARE NOT ON THE BILL.

*When `flag:boss_crimson_wyrm`:*

> The bill over Vorn's forge. PAID is chalked across it, fresh this morning. There is a sword hanging beside it now.

### Lantern Post  (The Last Lantern)

*At first:*

> The names of the Lamplighters, cut one under another down the post of the Last Lantern. The first is ORRIN.
>
> It has been cut deeper than all the others, by many hands, as if each of them had been afraid it would wear away.

*When `flag:boss_abyssal_eye`:*

> The names on the post of the Last Lantern. Beside ORRIN somebody has cut a small lamp, shuttered.
>
> Under the last name there is room for one more. The Lamplighter has stopped looking at that space as though it were a debt.

### Keep Gate  (Aurelle, the Crown City)

*At first:*

> Over the gate of the keep, the arms of Aurelle: a key, upright, and twelve stars. You have walked under it without looking up.

*When `flag:names_read`:*

> Over the gate of the keep, the arms of Aurelle: a key, upright, and twelve stars.
>
> Twelve. You have walked under it a dozen times. You count them again anyway.

*When `flag:year_turned`:*

> Over the gate of the keep, the arms of Aurelle: a key, upright, and twelve stars. Somebody has hung a wreath on it. January greenery, which is to say, mostly sticks.

### Maren Chair  (Brindlewick)

*At first:*

> Elder Maren's chair. Nobody else sits in it. You notice it does not face the square, like the others. It faces west, down the road, toward the meadow and the fire.

*When `flag:maren_east`:*

> Her chair, empty. She left in a hurry, on a borrowed horse, at her age, and still folded the blanket.

*When `flag:year_turned`:*

> Her chair, by the first house. Somebody has put a lantern on the seat so that it is not empty, and somebody lights it.

---

## 9. What people say as the story moves

*Source: `data/story.gd` (PEOPLE, LEADERS_AFTER, TOWN_AFTER, SCOUT_AFTER, WAKING). These replace or join what someone says between errands.*

### The people the story adds

**Tam Ashby**

> Mind the stones. Every one of them is somebody. The same somebody.
>
> I count them at dawn. It passes the time, and it is the only arithmetic I have ever been needed for.
>
> You came from the west. You always come from the west.

*When `flag:year_turned`:*

> I went out at dawn to count them, from habit. Ten thousand nine hundred and fifty-seven. Then I stood there a good while, and nobody came from the west.
>
> I am going to learn the names of some flowers. I have had enough of stones.
>
> My lady. ...No. I shall never manage that. Knight.

*When `flag:vigil_done`:*

> A nurse. I keep saying it over. A nurse.
>
> There is a mark on my wall that is not a tally. Do not count it.
>
> Mind the stones. I say it to everyone. There is only ever you.

*When `flag:king_lives`:*

> Further east than you have ever been. I have started a clean wall for it.
>
> If you ever meet whoever lights that fire, tell them the warden says thank you. Thirty years, and I never once caught them at it.
>
> Mind the stones. I say it to everyone. There is only ever you.

**Elder Maren**

> Thirty years unpruned. Hesper would have had something to say about that.
>
> I am too old to walk back. I find I do not want to.
>
> Go on. I will be here. I have had a great deal of practice at waiting.
>
> Corwin has the fire while I am away. He grumbled. He will do it properly; he only grumbles at things he means to do properly.

*When `released:12`:*

> All twelve. I heard the bells from here. Go down, then. Do not come and say goodbye first; I am no good at it, and you will only be back in the morning.
>
> If he asks for me... no. He will not ask for me. Tell him the child slept well. It is what I always told him.
>
> I buckled that armour. It has done thirty years. It will do one more stair.

### The leaders of the towns

**Castellan Odric**

*When `flag:boss_last_titan`:*

> The east wall is rubble and I have never slept so well. Do not tell the garrison.
>
> I laid the first new stone myself. Crooked. Bryn would have had it out again.

*When `flag:king_lives`:*

> You know what is under my feet. So do I. We need not discuss it on the stairs.
>
> Thirty years I let this city think he was dead. Nobody ever asked to see a grave. People are kinder than you would think, or lazier.

*When `flag:year_turned`:*

> Forty-nine. I looked in a glass this morning. I had been walking about as though I were nineteen and tired.
>
> There is a queen, and she will not sit on anything. I have had the throne dusted regardless.

**Archivist Lune**

*When `flag:boss_rootmother`:*

> I dreamed of her again. She was only gardening. She looked up and nodded, the way you nod to a neighbour.
>
> The Vale's maps hold. I check them every morning, the way you check a wound.

*When `flag:names_read`:*

> Twelve names. I say them over before I sleep. Somebody should.
>
> I go up the hill most nights now. I tell myself it is to take measurements.

*When `flag:year_turned`:*

> I dated a page this morning. An actual date. The first of January. I sat and looked at it for an hour.
>
> Every ledger in this building has started again where it stopped, mid-line. They do not know there was a gap. I know.

**Jarl Sigrun**

*When `flag:boss_white_death`:*

> It has stopped snowing. My people keep looking at me as if I had done it. I tell them who did.
>
> Thirty-one swords. We have given them back to the families. Some of the families cried. Some asked for the scabbard as well.

*When `flag:year_turned`:*

> We have had a thaw, and a flood, and an argument about whose field the flood was in. It is the best week I can remember.
>
> The hound came back. Old and thin and very pleased with himself. He sleeps in the hall. Nobody has dared to move him.

**Sun-Speaker Isra**

*When `flag:boss_sun_tyrant`:*

> The sun does not answer me any more. I talk to it anyway. It is restful, talking to something that is not listening.
>
> The burned pilgrims have their shadows back. They keep turning round to look at them.

*When `flag:year_turned`:*

> I have seen four sunsets now. I am told one stops counting them eventually. I do not intend to.
>
> It is cold at night! Nobody told me the desert was cold at night. Nobody alive knew.

**Thane Borik**

*When `flag:boss_bell_keeper`:*

> The forge bells ring the right hour and I had forgotten how much I hated the wrong one.
>
> The belfry is quiet. I went down and stood in it. It is just a room with a bell in it. That is all it ever should have been.

*When `flag:year_turned`:*

> We are casting a new bell. No crack in this one. I have had every apprentice check, and then I checked the apprentices.
>
> Twelve. I count them every night. Twelve, and then I can sleep.

**Lorekeeper Ysolde**

*When `flag:boss_world_eater`:*

> They found a barn in the Coil with the tally still chalked on the door. His hand. Every sack accounted for.
>
> I have crossed out the word serpent four hundred times. My wrist aches. It is worth it.

*When `flag:year_turned`:*

> The book is finished. Do not ask to read it. It leaves this room over my dead body, which I am now, I understand, entitled to have.
>
> I am ninety-one. I found that out on Tuesday. I had been eighty for some time.

**Windwarden Aeris**

*When `flag:boss_storm_herald`:*

> Stars, every night. I have stopped the children pointing; they were getting cricks in their necks.
>
> The storm is gone and I keep looking up for it. You miss a thing you have stood under for thirty years. Even that.

*When `flag:year_turned`:*

> Snow on the high stair. Proper winter. I have had to learn how to grit a deck.
>
> She would have loved this wind. It goes somewhere. You can tell it means to arrive.

**Vael the Eclipse-Watcher**

*When `flag:boss_thousand_handed`:*

> The sun came out and I had nothing to write. Thirty years of ledger and the last entry is a blank line.
>
> The sleepers woke on different numbers. They have been arguing about it since. It is a very good sign.

*When `flag:year_turned`:*

> One bead back, for January. I moved a second one this morning. It is the second of January. I am told this will go on.
>
> Nothing to count but days. I had forgotten that days were for counting.

**Herald Seren**

*When `flag:boss_fallen_seraph`:*

> You did not hesitate. He asked for that. I am grateful and I cannot look at you. Give me a week.
>
> I polished that armour for him every morning. I am going to polish it once more, and then put it away.

*When `flag:year_turned`:*

> I have answered his letter. I burned the answer, as one does. I think he had it.
>
> The Court will want a new first Keeper for December. I have told them to ask me again in eleven months. Nobody should be asked in a hurry.

**Ashmother Kessa**

*When `flag:boss_crimson_wyrm`:*

> The Cathedral is cold. I walked in. First living thing through that door in thirty years that was not on fire.
>
> Vorn has his sword. He is unbearable. Let him be unbearable.

*When `flag:year_turned`:*

> I let the great hearth go out, and lit it again, and it lit. I did that four times. Do not tell anyone.
>
> My father is dead. I can say it now and have it be over. Thirty years I could only say it and have it be going on.

**Old Garrick**

*When `flag:boss_mountain_maw`:*

> Mountain's a mountain again. I went and sat by the Crucible and told her about it. She always liked to be told how a shift ended.
>
> No tremors. My cup stays where I put it. I keep checking the cup.

*When `flag:year_turned`:*

> Winter on the upper stair, they tell me. I have not seen a winter since I had hair.
>
> Staked a new claim. Named the seam for her. Durra's Reach. It is a good seam. Patient.

**The Lamplighter**

*When `flag:boss_abyssal_eye`:*

> It is only dark out there now. I had forgotten that dark could be only dark.
>
> Nothing is listening. I talk to myself and nobody takes it down.

*When `flag:year_turned`:*

> I slept. Two days, they say. I dreamed of nothing at all. It was the finest thing I ever saw.
>
> I shall keep the lantern lit. Not because of what is out there. Because it is a nice thing to see from a long way off.

**Old Corwin**

*When `released:4`:*

> Maren does not sleep, you know. Has not for years. Goes out at dusk with an armful of sticks. I have decided it is none of my business.
>
> You have a look about you lately. As if you had remembered where you left something.

*When `flag:maren_east`:*

> She left me the fire. Did not ask. Just looked at me, and then at the woodpile, and got on Tobin's mare.
>
> I stack it wrong, apparently. Thirty years of watching her from my window and I stack it wrong.

*When `flag:year_turned`:*

> I light it of an evening. Somebody ought to. You never know who is on the road.
>
> I told her she talked nonsense for thirty years. I had it cut on a stone that I was wrong. Small letters. But cut.

### Townsfolk

**Brindlewick**

*When `released:1`:*

> They say it has stopped snowing somewhere. Or stopped something. News is not what it was.
>
> Elder Maren has taken to looking down the east road of an evening. As if it might have post.

*When `flag:maren_east`:*

> Maren went east on Tobin's mare. At her age. Did not even stop for her shawl.
>
> Corwin has been walking out to the meadow at dusk with an armful of sticks. Says it is none of our business.

*When `flag:year_turned`:*

> Maren's chair has a lantern on it. Corwin does that. Do not tell him you noticed.
>
> The carp in the Stillwater have gone to the bottom for the winter. There is a winter. Imagine.
>
> My mother died on Tuesday. Ninety-four. She said it was about time and she was right. Thank you, knight. I mean that.

**Aurelle, the Crown City**

*When `flag:boss_rootmother`:*

> The roots in the Vale road have stopped growing. Carters measured. Not an inch since Tuesday.
>
> My pear tree dropped its blossom. All of it, in a night. I thought it was sick. It is setting fruit.

*When `flag:boss_last_titan`:*

> No smoke on the eastern sky this morning. First time I can remember.
>
> The refugees are talking of going home. To the March! There is nothing there. But it is theirs.

*When `flag:boss_rootmother & flag:boss_last_titan`:*

> The east wall is rubble and the Vale is only a vale. I do not know what to be afraid of. It is a wonderful feeling.
>
> Lune goes up the hill at night to look at her stones. She says there are more of them lit each time.

*When `flag:year_turned`:*

> There are twelve bells in this city and they have all been rung today. Some of them twice.
>
> The Castellan was seen laughing. On a landing. There are witnesses.
>
> The crown? Nobody knows. There is talk of a knight. There is always talk of a knight, but this time it has a name on it.

**Hrimhold**

*When `flag:boss_white_death`:*

> It stopped snowing. I keep going out to check.
>
> Jarl Sigrun had a name cut on the wall last night. An old one. She cut it herself.
>
> They say an old hound that lay under a window in Aurelle for thirty years has got up and started north. He will be here by spring.

*When `flag:year_turned`:*

> The eaves are dripping. I stood under one for an hour. My wife thinks I have gone soft.
>
> There is water in the ford. Running water. The raiders came down to look at it too. Nobody drew.

**Tal Oasis**

*When `flag:boss_sun_tyrant`:*

> The sun went down. I watched it go. I cried, and I am not ashamed.
>
> There are stars over the temple. Isra is teaching the little ones their names.
>
> I slept in the dark last night. Proper dark. I had forgotten what it is for.

*When `flag:year_turned`:*

> It rained. On the Sunscar. The children did not know what to do with their hands.
>
> We had an evening and then a night and then, would you believe it, another morning.

**Deepforge Hold**

*When `flag:boss_world_eater`:*

> The Veins have gone still. No more breathing in the walls.
>
> They found a barn down in the Coil. A whole barn. Full of good grain, dry as the day it was stacked.

*When `flag:boss_bell_keeper`:*

> The forge bells keep the right hour now. I had forgotten there was a right hour.
>
> No thirteenth stroke last night. I lay awake waiting for it. Old habits.

*When `flag:boss_bell_keeper & flag:boss_world_eater`:*

> Quiet in the deep halls and quiet in the Veins. A dwarf could get some work done.
>
> Ysolde has taken her serpent book down off the high shelf. She is writing in the back of it.

*When `flag:year_turned`:*

> The lift brought down snow on its roof. Real snow. Petra tried to forge it.
>
> The bells rang twelve at midnight and then stopped. Borik stood there waiting for another. It did not come.

**Skyhaven**

*When `flag:boss_storm_herald`:*

> Stars. I had been told about stars. They undersold it.
>
> The wind dropped. The whole town went out on the decks and just stood there in it.
>
> Aeris has a hawk on her glove these days. She will not say where it came from.

*When `flag:year_turned`:*

> Frost on the rail this morning. The goats were scandalised.
>
> You can see the whole kingdom from the stair, and every chimney in it is smoking. It must be cold down there. Good.

**The Astral Court**

*When `flag:boss_fallen_seraph`:*

> The red has gone out of the cracks. The light in the Sanctum is only light.
>
> He asked for someone who would not hesitate. I hope they did not. I hope it was quick.

*When `flag:boss_thousand_handed`:*

> The sun came out over the Reach. Thirty years. It is smaller than I remembered.
>
> The sleepers have stopped counting. One of them asked for soup.

*When `flag:boss_thousand_handed & flag:boss_fallen_seraph`:*

> The eclipse is over and the Sanctum is quiet. We do not know what to pray for. It is restful.
>
> Seren reads a letter every evening. The same one. He does not look unhappy.

*When `flag:year_turned`:*

> The Court sang the hymn through. We remembered the second note. Then the third.
>
> Vael has put away the ledger. She says there is nothing left that wants counting.

**Brimhold**

*When `flag:boss_mountain_maw`:*

> No tremors. I set a cup on the table last night and it was still there this morning.
>
> Garrick went up to the Crucible and sat by it a good while. Talking, somebody said. To the rock.

*When `flag:boss_crimson_wyrm`:*

> There is a sword over Vorn's forge with PAID chalked under it. He chalks it fresh every morning.
>
> The ash has stopped falling. I swept my step and it stayed swept.

*When `flag:boss_crimson_wyrm & flag:boss_mountain_maw`:*

> The mountain is a mountain and the Cathedral is a hole in the ground. Garrick is staking claims on both.
>
> No ash this week. You can see clear across the Shelf.

*When `flag:year_turned`:*

> Kessa let a hearth go out. On purpose. Just to see it lit again.
>
> It is cold on the upper stair. Cold! I have sent up for a coat. I have never owned a coat.

**The Last Lantern**

*When `flag:boss_abyssal_eye`:*

> It is only dark out there now. You would not think there was a difference. There is a difference.
>
> Nothing is listening. I said a rude word at the Pit to be sure.

*When `flag:year_turned`:*

> The Lamplighter slept. Two days. We took turns with the wick and did not wake him.
>
> Somebody went out on the black shore without a light, for a dare. Came back bored.

### The scouts outside each lair, once the beast is gone

> It is done, then. I have been camped at this door longer than I like to say.
>
> I heard it. At the end. It sounded like a person. I am going to tell myself I imagined that.
>
> I think I shall go home. I think I have a home. It has been a while since I looked.

### Waking at a fire after dying

> You wake beside the fire.
>
> You wake beside the fire. It was lit for you.
>
> A fire. Somebody has been here, and gone.
>
> You wake beside the fire. The kindling was laid the way a nurse lays it: small, and dry, and plenty.

*While Maren is in the garden:* "You wake beside the fire. It is stacked badly and burning well. Corwin's work."  *After the year turns:* "You wake beside the fire. It is morning, and a different morning from the last one."

---

## 10. The twelve towns' own stories

*Source: `data/questlines.gd` (LINES). Each boss has a questline of thirteen chapters. Below, for each chapter: its name, the line that opens it, and the line that closes it. The quests inside a chapter are assembled from these and from a few shared sentences (scouting, a supply run, a purge, a hunt), which are not repeated here.*

### The Snow That Stays  (The White Death)

1. **A Stranger at the Longfire.** Hrimhold does not trust outsiders. Jarl Sigrun will hear you only after you have bled a little for her people.  *Closes:* The Jarl nods. It is as much welcome as Hrimhold gives.
2. **Tracks in the Snow.** Hunters are vanishing on Pinewatch Trail. The tracks they leave end in a single enormous print.  *Closes:* Whatever made that print walks on four legs and carries iron in its back.
3. **The Empty Larder.** The stores are failing early. Without frost shards to keep the meat, Hrimhold starves before midwinter.  *Closes:* The larder is cold again. The town will eat.
4. **Raiders at the Ford.** Frost raiders have taken the frozen ford. They are not here to plunder; they are running from something.  *Closes:* A captured raider says only: it took our chieftain's sword and kept walking.
5. **The Swords in Its Back.** Ulf Ironbrow has forged for every hunter who went after the beast. He wants to know how many blades it carries now.  *Closes:* Ulf counts them twice. Thirty-one.
6. **Grandmother's Count.** The oldest woman in Hrimhold remembers the last long winter, and what the town did to end it.  *Closes:* She tells you what they did. It did not work then either.
7. **The Wisp Lights.** Blue lights drift over the Rime Fields at night, always toward the Keep. Sigrun wants them followed.  *Closes:* The lights gather where the beast sleeps, like moths at a cold lamp.
8. **A Bargain with Raiders.** Sigrun sends you to the raiders with an offer no Jarl has made in a hundred years: fight beside us.  *Closes:* The raiders will stand at the ford. It is not friendship. It will do.
9. **The Old Watchtower.** A tower older than Hrimhold overlooks the Frozen Keep. Its last watchman left a record carved in the wall.  *Closes:* The record ends mid-word. The claw marks begin where it stops.
10. **Thirty-One Names.** Marta keeps the names of the dead hunters sewn into a fur. She asks you to carry it to the Keep's door, so they see it done.  *Closes:* The fur hangs at the gate. The wind leaves it alone.
11. **The Third Blow.** The old lore says a wound from winter's own tooth freezes on the third strike. Ulf thinks the beast's ice can be turned on it.  *Closes:* The edge Ulf shows you is so cold it smokes.
12. **The Seal on the Keep.** Sigrun's line sealed the Frozen Keep. Only she can open it, and only with shards enough to feed the ward.  *Closes:* The ward takes the shards and goes dark. The door is only a door now.
13. **The White Death.** There is nothing left to prepare. The Jarl walks you to the Keep herself and does not say goodbye.  *Closes:* Hrimhold lights the Longfire for you. Winter, for the first time in memory, begins to end.

### The Green Hunger  (The Rootmother)

1. **The Archivist's Errand.** Archivist Lune has maps of the Golden Vale that no longer match the land. The forest has moved, she says, and she wants proof.  *Closes:* Your sketches match nothing in her archive. She is delighted and afraid.
2. **Roots in the Road.** Carters report roots breaking through the Vale road overnight, thick as a man. Something below is growing toward Aurelle.  *Closes:* The roots all point the same way: east, to the ruins.
3. **The Farmers Who Stayed.** Three farms in the Vale refused to leave. Lune wants them brought in before the green reaches their doors.  *Closes:* Two families come. The third door is already overgrown.
4. **Spores.** The bats of the Vale carry something on their wings now. Hale the smith wants a sample kept well away from his forge.  *Closes:* Under Lune's glass the spores are tiny seeds, each with a root already reaching.
5. **The Verdant Ruins.** East of the Vale an old city has drowned in leaves. Lune believes the hunger started there, and that it was planted.  *Closes:* Among the ruins stands a gate wrapped in living wood. It is breathing.
6. **A Stair Out of Sight.** Lune's oldest map shows a stair in the Vale that climbs above the clouds. Its ward answers only to living green.  *Closes:* The ward drinks the vine hearts and parts. The Endless Stair is open.
7. **The Gardeners.** The hunters in the ruins are not bandits. They tend the growth, and they call something in the Heartwood 'Mother'.  *Closes:* A dying gardener tells you she was a queen once, buried alive to feed her city.
8. **What Was Planted.** The archive holds a record of the burial. Lune needs the missing pages, which the gardeners keep as scripture.  *Closes:* The pages name the rite. It was meant to last one harvest.
9. **The Slime Tide.** The green has learned to walk. A tide of vine slimes is rolling out of the ruins toward the Vale farms.  *Closes:* The tide breaks at the Vale's edge. It will come again.
10. **Salt and Iron.** Venn the quartermaster remembers what kills roots: salt, iron, patience. He has two of the three.  *Closes:* The salted line holds. For now the Vale is Aurelle's again.
11. **The Mother's Voice.** Those who sleep near the ruins dream of a woman asking to be let out. Lune has started dreaming it too.  *Closes:* Lune burns her notes on the dream. Then she asks you what the woman looked like.
12. **The Seal on the Heartwood.** The wooden gate will open for vine hearts given freely. Lune hates that she knows this.  *Closes:* The living gate unknots. Beyond it something very old turns its attention to you.
13. **The Rootmother.** Lune will not come further. She asks only that you remember the queen had a name, though the archive has lost it.  *Closes:* The Vale's maps match the land again. Lune writes a name in the margin and will not say whose.

### Titanfall  (The Last Titan)

1. **The Castellan's Test.** Castellan Odric does not hire heroes. He hires people who clear roads and come back.  *Closes:* Odric grunts. You are on the roll.
2. **Wardens of the Road.** Bandits own the King's Road from Emberfall to the city gates. The crown wants it back.  *Closes:* The road is quiet. Carts are moving again.
3. **The Refugees.** Families are walking in from the east with ash in their hair. They all tell the same story about a walking hill.  *Closes:* A child draws it for you: a man made of walls, carrying a tower.
4. **Old Stone.** The Titan wears Aurelle's own masonry. Odric wants to know which fortress it was before it stood up.  *Closes:* It was the eastern bastion. Odric served there as a boy.
5. **Arrows in Its Shoulders.** A whole garrison emptied its quivers into the thing. The survivors are still on the road and still armed.  *Closes:* The deserters fall in behind you. Odric pretends not to notice.
6. **The Long Road East.** To reach the Cinder March you must cross the Vale, the ruins and the desert. Odric wants the way scouted and marked.  *Closes:* The way is marked. It is longer than anyone hoped.
7. **Cinders.** The March burns without flame. The raiders who live there have learned to breathe it; you will have to learn faster.  *Closes:* You can breathe the March now. It tastes of old chimneys.
8. **The Tower Club.** The Titan swings a watchtower. Hale wants a piece of its mortar to learn why it has not crumbled.  *Closes:* The mortar is mixed with something that was once alive.
9. **The Builders' Mark.** Every stone in the Titan carries the same mason's mark. The mason's line still lives in Aurelle.  *Closes:* The mason's granddaughter gives you the word that wakes stone. And the one that stills it.
10. **The Last Garrison.** A handful of soldiers still hold a ruin in the March out of pure spite. They will not leave without orders.  *Closes:* They take Odric's orders, and salute east before they go.
11. **Where It Sleeps.** The Titan returns each dusk to the Fallen Bastion and stands in the gap where it was once a wall.  *Closes:* It is trying to be a wall again. It has forgotten how.
12. **The Seal on the Bastion.** Odric sealed the Bastion himself to keep fools out. He needs cinder coal to burn the ward away.  *Closes:* The ward burns off like fog. Odric looks older without it.
13. **The Last Titan.** Odric cannot go. He asks you to use the stilling word if you can, and the sword if you cannot.  *Closes:* Aurelle's eastern wall is rubble at last. Odric lays the first new stone himself.

### The King Who Burns  (The Sun Tyrant)

1. **Water Rights.** In Tal Oasis a stranger earns the right to drink. Sun-Speaker Isra sets the price.  *Closes:* You may drink. Isra watches to see how much.
2. **Raiders of the Dunes.** The dune raiders take water at spear-point and leave the wells fouled behind them.  *Closes:* The wells run clear. The raiders have gone to ground.
3. **The Sun-Speaker's Burden.** Isra hears the sun, and lately it screams. She needs sun glass to quiet it long enough to listen.  *Closes:* Through the glass the scream becomes a voice. It is giving orders.
4. **A King's Road of Glass.** The sand of the Sunscar has fused into a road that leads straight to the old temple. People walk it and do not return.  *Closes:* The road is warm underfoot at midnight.
5. **The Burned Pilgrims.** Pilgrims come back from the temple without shadows. Dakar the smith says they do not sleep either.  *Closes:* The pilgrims say the king is generous. They cannot say with what.
6. **Slimes of the Deep Sand.** Something is hollowing the dunes under the caravan route. Nima's traders will not move until it is dug out.  *Closes:* The caravans roll. Nima pays in full, which is rare.
7. **The Coronation Stone.** Isra's order keeps the stone on which the Tyrant was crowned. It has started to glow.  *Closes:* The stone shows his face as it was. He looks tired.
8. **Wisps at Noon.** Sun wisps now hunt in daylight and in packs. Each one carries a spark of the king's attention.  *Closes:* With the wisps gone the oasis feels unwatched for the first time in years.
9. **The Raider Queen.** The raiders have a queen who once served the Tyrant as a general. She will talk, if you can reach her.  *Closes:* She tells you how he fights: from above, and never twice the same way.
10. **Shade.** Isra asks for the oldest thing in the desert: shade. Enough cloth to roof the square against what is coming.  *Closes:* The square is roofed. The children think it is a festival.
11. **The Beam.** Survivors agree on one thing. When he levels his spear, the light comes at chest height, then low.  *Closes:* You have practised until your knees remember.
12. **The Seal on the Temple.** The temple's ward is sunlight itself. Only sun glass enough to drink a noon can break it.  *Closes:* For one breath the Sunscar is dark at midday. The temple door stands open.
13. **The Sun Tyrant.** Isra blesses you in the sun's name, then in her own, which she says counts for more.  *Closes:* The sun over Tal Oasis is quiet. Isra sleeps for a day and a night.

### The Last Bell  (The Bell Keeper)

1. **Under the Mountain.** Deepforge has no sky and little patience. Thane Borik will judge you by what you carry out of the dark.  *Closes:* Borik weighs the ore in his hand and finds you worth feeding.
2. **The Rootways.** The tunnels up to Whisperwood are thick with slimes. Until they are cleared, Deepforge is cut off from the surface.  *Closes:* The Rootways are passable. The first surface trader in a year comes down them.
3. **Bells at the Wrong Hour.** The forge bells that keep Deepforge's time are ringing by themselves. Somewhere deeper, another bell is answering.  *Closes:* Grum counts the answering strokes. Thirteen.
4. **The Old City.** Below the Grotto lies the city Deepforge was dug to replace. Its dead have started walking the upper halls.  *Closes:* The dead carry bell-ringers' tools. They are going to work.
5. **Bat Season.** Cave bats are pouring up from the deep in numbers nobody has seen. Bats flee noise.  *Closes:* The bats thin. The noise that drove them does not.
6. **The Shaft to Cinderdeep.** Borik guards the only shaft to the underworld. He will show it to someone who has laid Deepforge's dead to rest.  *Closes:* Borik unbars the burning shaft. Cinderdeep lies open below.
7. **The Bellfounders' Guild.** The old city cast one great bell to call its people home. Petra's family were its founders.  *Closes:* Petra shows you the mould. The bell was cast with a crack already in it.
8. **What the Toll Does.** Miners caught by the toll fall where they stand and wake hours later, older. Borik wants it understood.  *Closes:* The toll does not stun. It takes a little time from you and keeps it.
9. **The Keeper's Chains.** Something huge was chained to the bell as its ringer. The chain was forged in Deepforge, and Grum has the tally.  *Closes:* The tally is short four links. It can reach further than anyone thought.
10. **Glowcap Light.** The Sunken Belfry is black as a sealed vein. Glowcaps will hold a light there when nothing else will.  *Closes:* The path to the Belfry glows a soft green. It is almost pretty.
11. **Thirteen Strokes.** The Keeper rings thirteen and then rests. Borik's scouts died learning that.  *Closes:* You know the count now. You know when to jump.
12. **The Seal on the Belfry.** Borik's grandfather sealed the Belfry with deep ore and a promise. Borik will break both.  *Closes:* The ore runs like water. The promise, Borik says, was a bad one.
13. **The Bell Keeper.** Borik gives you no speech. He hands you a wad of wax for your ears and laughs when you take it seriously.  *Closes:* The forge bells ring the right hour. Deepforge sleeps through the night.

### What the Serpent Ate  (The World Eater)

1. **The Lorekeeper's Price.** Ysolde keeps the one book about the serpent. She will let you read it for a favour, and then another.  *Closes:* She opens the book to the first page. Most of it is bite marks.
2. **The Crystal Veins.** The Veins hum, and lately the hum has a rhythm, like something breathing against the far wall.  *Closes:* The rhythm is slow. One breath to every forty of yours.
3. **The Hunters in the Dark.** Deep hunters stalk the Veins, and they have stopped taking prey. They are leaving it as offerings.  *Closes:* The offerings all lie pointing down the same tunnel.
4. **A Kingdom's Worth of Bones.** The book says the serpent ate a kingdom. Ysolde wants to know whether that is a figure of speech.  *Closes:* It is not a figure of speech. You found the granaries of a whole province, barns and all, inside it.
5. **Prisms.** Crystal slimes grow fat on whatever the serpent sheds. Their cores might show what it is made of.  *Closes:* Under the lens the core is a scale, folded a thousand times.
6. **The Verdigris Deep.** Past the Veins the stone turns green and wet. Things grow there that should need the sun.  *Closes:* The growth follows the serpent's warmth like a garden follows a wall.
7. **Six Eyes.** Every account mentions the eyes. Ysolde thinks the runes between them are a name, and names can be read.  *Closes:* You copied three runes before the wall moved.
8. **The Second Book.** A second copy of the serpent's book was kept in the eaten castle. It may hold the pages Ysolde's lacks.  *Closes:* The second book is whole. Its last page is a recipe.
9. **Skeleton Crews.** The dead of the eaten kingdom still man their walls inside the Coil. They do not know they lost.  *Closes:* You tell the dead captain the war is over. He thanks you and lies down.
10. **The Armourer's Dream.** Grum has heard that a single scale would make armour nothing could pierce. He wants one more than he wants to be sensible.  *Closes:* Grum holds the shed scale and is quiet for a long time.
11. **Sure Death.** Ysolde's book rates every beast. Beside the serpent someone has written two words and underlined them.  *Closes:* You have read the two words. You are going anyway.
12. **The Seal on the Coil.** The Coil is sealed with crystal and living vine, grown together. Ysolde can unpick it, given enough of both.  *Closes:* The seal comes apart in her hands like wet paper. Warm air rolls out.
13. **The World Eater.** Ysolde asks you to bring back the name between its eyes. She would like to know what to call the end of the world.  *Closes:* Ysolde writes the name in her book, closes it, and puts it on the highest shelf.

### The Sky Is Falling  (The Storm Herald)

1. **Thin Air.** Skyhaven hangs where the air is thin and trust is thinner. Windwarden Aeris wants to see how you move on a ledge.  *Closes:* You did not fall. Aeris has seen worse first days.
2. **The Endless Stair.** Harpies nest all along the stair, and the supply porters have stopped climbing.  *Closes:* The porters are climbing again, complaining the whole way.
3. **Feathers in the Wind.** Feathers longer than a man keep drifting down onto the isles, crackling. Corvin the smith will not touch them barehanded.  *Closes:* Corvin grounds the feather with a nail. It burns a hole in his bench.
4. **The Gale Isles.** The outer isles have gone silent. Aeris fears the storm has taken them and wants every beacon relit.  *Closes:* The beacons burn. Two isles answer; one does not.
5. **Skyward Hunters.** The sky hunters have turned from raiding to worship. They leave their kills on the high rocks for the storm.  *Closes:* The offerings are gone by morning. Something collects.
6. **Lira's Missing Ship.** Lira of the Docks lost a cloudship to a single stroke of lightning that came from below.  *Closes:* The wreck's mast is fused into glass. The crew's shadows are burned into the deck.
7. **The Storm That Stays.** Storms pass. This one has circled Stormspire for a year. Aeris reads weather like a book, and this page frightens her.  *Closes:* It is not weather. It is a nest.
8. **Storm Lanterns.** The way up to the Empyrean is hidden inside the storm. Feathers from the high winds will light it.  *Closes:* The lanterns catch. A golden stair shows through the cloud.
9. **Sentinels.** The Spire's old guardians have woken and taken the Herald's side. They hold the only path to the Eyrie.  *Closes:* The sentinels fall back up the Spire. They will not fall further.
10. **What It Heralds.** The old songs call it a herald. Aeris wants to know what it is announcing.  *Closes:* The song's last verse says: when the Herald falls silent, look up.
11. **Reading the Lightning.** Before it strikes, the air tastes of copper and the hair on your arms stands. Aeris can teach you to notice.  *Closes:* You taste copper in your sleep now. That is the lesson working.
12. **The Seal on the Eyrie.** The Eyrie is warded by wind that never drops. Enough sky feathers will give it something else to carry.  *Closes:* The wind takes the feathers and forgets the door.
13. **The Storm Herald.** Aeris ties a red cord to your wrist. Skyfarers do it so that the body can be known.  *Closes:* The storm over Stormspire unwinds. For the first time in thirty years, Skyhaven sees stars.

### The Counting Dark  (The Many-Handed)

1. **The Eclipse-Watcher.** Vael has watched the same eclipse for thirty years. It has not ended. She needs hands that are not hers.  *Closes:* Vael marks your name in a ledger with a great many crossed-out names.
2. **The Edge of Light.** Beyond the Halo Fields the light of the Empyrean simply stops. Vael wants the edge measured.  *Closes:* The edge has moved eleven paces since her last measure. Inward.
3. **Counting.** Those who linger at the Reach start counting and cannot stop. The Court's healers have a ward full of them.  *Closes:* Every patient is on the same number.
4. **Guardians Gone Dark.** Seraph guards posted at the Reach have turned their spears around. They stand facing the Court.  *Closes:* The fallen guards had tally marks cut into their gauntlets.
5. **Halo Shards.** Light itself shatters near the eclipse. Auriel the Maker thinks the shards can be set into a lamp the dark cannot eat.  *Closes:* Auriel's lamp burns black-white. It hurts to look at and you are glad of it.
6. **Void Dust.** The dark sheds. Thessaly sells the dust at a scandalous price to people who should know better.  *Closes:* Thessaly agrees to stop. She does not agree to refund.
7. **A Thousand Fingers.** A survivor says it counts on its fingers, and that it has enough of them to count everyone.  *Closes:* It is counting the living. It is nearly done.
8. **The Six Palms.** Vael's oldest chart shows six hands raised around a black sun, each with an eye in the palm.  *Closes:* The eyes are open in her chart now. They were closed last year.
9. **Bats of the Reach.** Void bats carry the count from the Dais out into the world, a number at a time.  *Closes:* With the bats gone the count stutters. It starts again from one.
10. **The Lamp-Line.** Vael wants a line of Auriel's lamps from the Court to the Dais, so that there is a way back.  *Closes:* The line is lit. From far off it looks like a seam in the dark.
11. **The Last Number.** Vael has worked out what number it is counting to. She will not say it aloud and writes it down instead.  *Closes:* You have read the number. It is not very large.
12. **The Seal on the Dais.** The Dais is sealed by the eclipse itself. Enough broken light will open it for a moment.  *Closes:* The black sun blinks. The Dais is open.
13. **The Many-Handed.** Vael closes her ledger. She says that whatever happens, the count ends today.  *Closes:* The eclipse ends after thirty years. Vael watches the sun come out and has nothing to write.

### The Sword in the Wyrm  (The Crimson Wyrm)

1. **Ash and Welcome.** Brimhold welcomes anyone who can stand the heat. Ashmother Kessa decides who can.  *Closes:* You are still standing. Kessa hands you water that is nearly cool.
2. **Imps.** Imps are stealing coal from the hearths, and a town down here lives or dies by its hearths.  *Closes:* The hearths are safe. The imps have learned your face.
3. **Ashfall.** The road down from the Veins is buried deeper every week. Kessa wants it cleared before Brimhold is sealed in.  *Closes:* The road is open. Ash is already settling on it again.
4. **The King's Sword.** There is a sword in the Wyrm's back. Vorn the smith says it was forged in Brimhold, for a king who never paid.  *Closes:* Vorn still has the bill. He has kept it for the principle.
5. **The Obsidian Road.** The road to the Cathedral is black glass, laid by the Wyrm's breath over an older road of stone.  *Closes:* Under the glass you can see the old road, and the people still on it.
6. **Cinder Knights.** The king's guard followed him down and burned with him. They walk the Obsidian Road still, on fire and on duty.  *Closes:* A knight speaks before he falls: the king struck first, and missed the heart.
7. **Hearth Coal.** Brimstone keeps Brimhold breathing. Kessa needs it stockpiled before she will spare anyone for a hunt.  *Closes:* The stockpile is full. Kessa counts it and almost smiles.
8. **The Stair Nobody Takes Twice.** Past the Magma Shelf a stair goes down into something worse than fire. Kessa will show it, for a price in brimstone.  *Closes:* Kessa unlocks the stair to the Abyss, and tells you she will not come looking.
9. **Sable's Wager.** Sable is taking bets on whether the Wyrm is asleep or waiting. She wants someone to go and look.  *Closes:* It is asleep. It is also dreaming, and the dreams are setting things alight.
10. **The Heart It Guards.** They say a wyrm's heart burns any sickness out of the one who is given it. The king wanted exactly that.  *Closes:* The king wanted it for someone. No one down here remembers who.
11. **Fire on the Floor.** Its fire rolls along the ground like water. Kessa makes you practise on burning oil until you stop singeing your boots.  *Closes:* Your boots survived the last run. Kessa calls that ready.
12. **The Seal on the Cathedral.** The Cathedral was sealed to keep the Wyrm asleep. Breaking the seal will wake it. That is the point.  *Closes:* The seal cracks. From inside comes one long breath, drawn in.
13. **The Crimson Wyrm.** Vorn asks you to bring back the sword. Kessa asks you to bring back yourself.  *Closes:* The king's sword hangs over Vorn's forge, paid for at last.

### The Mountain Wakes  (The Mountain Maw)

1. **Forty Years a Miner.** Old Garrick dug the mountain for forty years before it opened its eyes. He wants someone to hear what he knows.  *Closes:* Garrick talks until the fire burns low. You understand perhaps half.
2. **The Magma Shelf.** The Shelf was Garrick's best seam. Now it crawls with things born out of the heat.  *Closes:* The Shelf is quieter. The mountain is not.
3. **Tremors.** Brimhold shakes on a schedule. Garrick has been timing it and says the mountain is chewing.  *Closes:* The tremors match a jaw closing. Something is still in it.
4. **The Lost Shift.** Twenty miners went in on the day the mountain woke. Their lamps were seen moving for a week afterward.  *Closes:* You found their lamps arranged in a ring, still warm.
5. **Embers That Think.** The ember wisps on the Shelf move like a crew working a seam. Garrick recognises the pattern.  *Closes:* The wisps are the lost shift. They are still digging.
6. **Skin Like Stone.** Miners who breathe the Shelf too long turn grey and slow. Vorn thinks the same thing happened to the mountain, the other way round.  *Closes:* The mountain was alive first. It only looked like stone.
7. **The Castles on Its Brow.** There are fortresses built on the Maw's head by people who took it for a hill. Some still fly banners.  *Closes:* The banners are all Aurelle's: four garrisons, sent up in thirty years to hold it down. None of them came back.
8. **Falling Sky.** When it roars, the cavern roof comes down. Garrick can read where from the dust.  *Closes:* You can read the dust too. It gives you one heartbeat's warning.
9. **The Heart Seam.** Garrick's last dig struck something that beat. He covered it over and told no one.  *Closes:* You uncovered it. It is as wide as a house, and slow.
10. **Brimstone for the Crucible.** Only heat answers heat. Sable can get the brimstone, and Garrick knows where to pack it.  *Closes:* The charges are set along the Crucible's rim.
11. **A Mountain's Patience.** Garrick says the trick with a mountain is never to hurry. It has already waited longer than you can.  *Closes:* You have learned to wait through a roar and move in the quiet after.
12. **The Seal on the Crucible.** The miners sealed the Crucible in a panic, with whatever burned. Garrick can open it the same way.  *Closes:* The seal burns through. The heat beyond is like a held breath.
13. **The Mountain Maw.** Garrick walks you to the edge and stops. He says he has been in there once, and that once is what a man gets.  *Closes:* The mountain is only a mountain. Garrick stakes a new claim on it the same day.

### The Best of Us  (The Fallen Seraph)

1. **The Herald's Grief.** Herald Seren speaks for the Court, and the Court does not speak of him. Prove you can keep a confidence.  *Closes:* Seren says his name once, quietly, and then never again.
2. **The Empyrean Gate.** The gate guards answer to no one now. They stand where he posted them and attack what approaches.  *Closes:* The gate is passable. The guards died facing outward, as ordered.
3. **Six Wings.** He had six wings. Two were taken as punishment, which is how the Court tells it.  *Closes:* A guard's journal says he tore them off himself.
4. **The Broken Halo.** When he fell his halo shattered across the Halo Fields. The shards still try to return to him.  *Closes:* The shards in your pack all lean the same way.
5. **Wisps of the Choir.** The lights in the Fields are what is left of his choir. They sing a single held note.  *Closes:* The note is the first of a hymn. They cannot remember the second.
6. **What He Refused.** Seren admits there was an order. He will say only that it was lawful.  *Closes:* It was lawful. Auriel made the blade for it and has not forged a weapon since.
7. **The Thorned Crown.** The crown he wears was not a punishment either. Thessaly sold him the thorns.  *Closes:* He asked for thorns that would not stop hurting. He paid double.
8. **The Choir Hunters.** Some of the Court's archers followed him down. They hunt anyone who comes to end his penance.  *Closes:* The last archer says he does not want to be saved. He wants to be stopped.
9. **The Sanctum.** He fell into the oldest sanctum in the Court and has stood on its altar ever since, sword in hand.  *Closes:* The altar stone is worn into two footprints.
10. **Red in the Cracks.** His armour is splitting, and what shows through is not light. Seren needs to know how far it has gone.  *Closes:* It has gone to the heart. There is not long.
11. **Mercy.** Seren asks whether you would rather fight him angry or grieving. It is not a rhetorical question.  *Closes:* You chose. Seren writes it down and seals the letter.
12. **The Seal on the Sanctum.** The Sanctum is sealed with his own halo. Bring enough of it together and it will open, wanting to be whole.  *Closes:* The shards fuse and the door swings wide. The light inside is red.
13. **The Fallen Seraph.** Seren gives you the sealed letter to read afterward. He says it will make sense then.  *Closes:* The letter says: thank you. He asked us to send someone who would not hesitate.

### Before There Was Light  (The Abyssal Eye)

1. **Close to the Light.** At the bottom of the world one lantern burns, and one old man keeps it. He asks what you are willing to see.  *Closes:* The Lamplighter trims the wick and says you will do.
2. **The Long Descent.** The stair from the Magma Shelf is the only way in or out. It needs holding.  *Closes:* The stair is held. For now things only come up it slowly.
3. **Oil.** The lantern burns void dust rendered to oil. Without it the Last Lantern is only a name.  *Closes:* The reservoir is full. The flame stands a hand taller.
4. **The Ones Who Listen.** Nyx forges in the dark by ear. She says the Abyss has a sound, and that it changed when you arrived.  *Closes:* It is listening for you now, Nyx says. Specifically.
5. **The Chained Span.** A bridge of chain crosses the dark, forged by the first people to come down here. Something is testing every link.  *Closes:* The Span holds. Three links are scored halfway through.
6. **Shades.** The shades on the Span were lamplighters once. Each one let the lantern go out, one time.  *Closes:* A shade stops at the edge of your light and bows before it goes.
7. **What the Chains Hold.** The chains were not made to cross the dark. They were made to hold something in it.  *Closes:* The great chains run down into the Pit. Two have already broken.
8. **Wick's Ledger.** Wick sells light by the hour and keeps a ledger of who did not come back for change.  *Closes:* Wick asks you to read him the last page. He can no longer make himself.
9. **The Lightless Sea.** Beyond the Span the dark is deep enough to have tides. The Lamplighter wants its shore marked.  *Closes:* Your markers are still burning. Nothing has ever burned there before.
10. **Seeing Through.** It shows you things that are not there and hides those that are. Nyx can teach you to trust the floor.  *Closes:* You crossed the forge blindfolded. Nyx is nearly impressed.
11. **The First Lamplighter.** The Lamplighter is not the first. He shows you the names, and the space left under his own.  *Closes:* He offers you the chisel. You hand it back for now.
12. **The Seal on the Pit.** The Pit opens for those who have walked in the dark long enough to stop fearing it. Or for enough dust to pass for it.  *Closes:* The dark around the Pit draws back like a lid.
13. **The Abyssal Eye.** The Lamplighter gives you a candle stub. He says the lantern started as one of these.  *Closes:* The Last Lantern burns steady. For the first time the Lamplighter sleeps.

---

## 11. Small text

### What a locked door says

- **Climb the hill path** (in The King's Road): A path goes up into the hills from here. You have somewhere to be first.
- **Take the overgrown road south** (in The King's Road): An old road goes south from here, under brambles as thick as your arm. Nobody has cut them back in years, and nobody on the King's Road seems to want to say why.
- **Go out by the postern** (in Aurelle, the Crown City): A small iron door in the city wall, barred on this side. The bar has rusted into its brackets. Somebody oils the hinges, all the same.
- **Open the nursery door** (in Aurelle, the Crown City): The door of the nursery wing. Locked. There are thirty years of dust on the handle and none at all on the step, as if somebody stood here often and never went in.
- **Go down under the city** (in Aurelle, the Crown City): A door under the keep, banded with iron, barred from this side. A guardsman's stool stands in front of it. The stool is worn. The floor in front of the stool is worn.
- **Go down to the Keepers' Hall** (in Aurelle, the Crown City): A stair down from the keep to a pair of doors with the twelve months carved on them. Locked. January is nearly worn away with touching.

### On falling

> You fall
>
> The road stops here, for tonight.

### What the knight knows so far (the recap page), one line for each thing learned

> You woke beside a fire somebody else had lit, with a sword and a helm and no orders. A road ran east.
>
> Elder Maren of Brindlewick sent you east to Aurelle. She looked at you for a long time first, and what she said was about slimes.  *(`flag:prologue_done`)*
>
> Above the King's Road there is a ring of twelve standing stones. A month on each, a name under the month, and the same date on all twelve.  *(`quest:year_01:done`)*
>
> On that date, thirty years ago, every record in the kingdom stops in the middle of a line. People remember a bell that rang too many times, and then the next morning, and nothing between.  *(`quest:year_02:done`)*
>
> When one of the twelve great beasts dies its month moves on, its stone lights, and something comes back to you: a month, a face, a voice saying something kind.  *(`released:1`)*
>
> They were not beasts. They were the King's own household: the twelve Keepers of the Months.  *(`flag:names_read`)*
>
> South of the King's Road, a man called Tam Ashby has buried you ten thousand nine hundred and fifty-seven times. You always come from the west. You never get there.  *(`quest:year_06:done`)*
>
> The King is not dead. He went down under the city that night, and Castellan Odric, who was nineteen, barred the door behind him and has stood in front of it since.  *(`flag:king_lives`)*
>
> Maren was nurse to the King's daughter, who was dying, and who was gone from her bed at the thirteenth stroke. She has lit a fire for a knight every night for thirty years.  *(`quest:year_10:done`)*
>
> The King would not turn the year. He asked the twelve to hold their months so that midnight should never come. Nobody has told him the bed is empty.  *(`quest:year_11:done`)*
>
> Eleven of them said yes. Not one said it was for him. One was never asked.  *(`quest:year_12:done`)*
>
> He made it out of a held morning, a number counted aloud, and an hour that a bell-ringer swore did not exist: out of every kind thing anybody did for her that year.  *(`flag:daybook_read`)*
>
> All twelve stones are lit. The socket in the middle of the Ring is the shape of a key, and the key is under the city.  *(`flag:undercroft_open`)*
>
> He knows you. His hand is still on the key.  *(`flag:boss_hollow_king & !flag:year_turned`)*
>
> You turned it. It is January. Your name is Ysmay, and you did not die.  *(`flag:year_turned`)*

