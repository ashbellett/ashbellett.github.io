---
layout: page
title: Wand and Wit
description: "A spellcasting, multiplayer duelling game built in Rust."
permalink: /projects/wand-and-wit
project: true
image:
  path: /assets/img/projects/wand-and-wit.jpg
  width: 640
  height: 360
  alt: "A magic duel on a forest path in Wand and Wit"
twitter:
  card: summary_large_image
---

{%- comment -%}
The Wand and Wit project page. The screenshots are JPEGs in
assets/img/projects/wand-and-wit, rendered headless by the game's native client
on the ultra preset at 1920 by 1080. Whole frames are scaled to 1280 by 720;
the spell shots are the middle 1280 by 720 of the frame, so the spell reads
larger. Each cast animation is eight frames of a strip in two rows of four.
Each JPEG is at most 200 kB: a busy frame is encoded with cjpeg at the
highest quality that fits. The galleries are HTML blocks, which kramdown
leaves as they are, so a caption's apostrophe or quotation mark is written
as an entity. The timing figure's numbers are fire bolt's in the game's
docs/design/SPEC.md.
{%- endcomment %}

# Wand and Wit

Wand and Wit is a spell duelling game I'm building for 2 to 10 players, played in third person in a bright fantasy world drawn with ink outlines. You pick a character and five spells, lock on to an opponent and trade spells with them, one duel at a time. Every spell has a wind-up you can see and a flight you can follow, so a duel is won by reading your opponent and answering with a block or a dodge. The last player or team standing wins.

It's written from scratch in Rust on a game engine of my own. It plays in the browser at [wandandwit.com](https://wandandwit.com), in Chrome on a computer. A native build for Windows, macOS, Linux and SteamOS is on its way to Steam and plays on the same servers as the browser. The game is still in development.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/hero.jpg' | relative_url }}" alt="Seen over his shoulder on a forest path, the wizard calls a violet lightning bolt down on the witch across a stream" width="1280" height="720">
    <figcaption>A duel in the forest</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/biome-forest.jpg' | relative_url }}" alt="The forest map from the air: a turquoise river winding between stands of trees in clear morning light" width="1280" height="720">
    <figcaption>The forest from the air</figcaption>
  </figure>
</div>

## The duel

### One duel at a time

Look at an enemy who isn't already fighting and the lock-on starts a duel between the two of you. Until one of you falls or walks away, your spells reach only each other and nobody else can join in. Outlines and arrows show who's free to fight and where your opponent is.

Both of you are rooted for the duel's opening. The camera cranes up and circles in on your opponent, then cuts with a flash to an impact frame of them, frozen over a backdrop drawn for their wand, as their name slams in. A woodcut print and an inferno sunburst are two of the backdrops. The camera cuts back and eases home behind you a moment before "Duel!" flashes up and casting opens.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/duel-in.jpg' | relative_url }}" alt="The duel's impact frame: the wizard frozen in a calm pose over a purple backdrop drawn for his wand, speed lines rushing in" width="1280" height="720" loading="lazy">
    <figcaption>The opening: an impact frame of your opponent</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/duel-go.jpg' | relative_url }}" alt="Back behind the wizard on a forest path as the word Duel! appears over the witch" width="1280" height="720" loading="lazy">
    <figcaption>&ldquo;Duel!&rdquo;</figcaption>
  </figure>
</div>

### Read and answer

Every spell gives itself away. It shows a pose and a glow as it winds up, then a flight or a gathering over its target. Dodge while it's on its way and it lands where you stood. Raise your guard as it lands and it breaks on a disc of clear light. Do neither and it hits. The figure shows when each answer works against a fire bolt.

<figure class="chart">
{% include wand-and-wit/duel-timing.svg %}
<figcaption>A fire bolt from the cast to the hit, with the two answers to it.</figcaption>
</figure>

Blocking and dodging draw on one shared stamina, and a spell that empties it shatters the guard and staggers you. Someone who has just been knocked down, lifted or frozen can't be put under more straight away, so control doesn't chain. Only a black hole and a signature's freeze get through.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/tell.jpg' | relative_url }}" alt="Seen by the wizard, the witch glows gold in the stream as she winds up a spell at him" width="1280" height="720" loading="lazy">
    <figcaption>The tell: she&rsquo;s winding up at you</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/block.jpg' | relative_url }}" alt="Ice shards burst against a disc of clear light held up by the wizard" width="1280" height="720" loading="lazy">
    <figcaption>Block</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/dodge.jpg' | relative_url }}" alt="The wizard darts aside in a blur of speed lines" width="1280" height="720" loading="lazy">
    <figcaption>Dodge</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/hit.jpg' | relative_url }}" alt="The screen washes red as the spell lands on the wizard" width="1280" height="720" loading="lazy">
    <figcaption>Or take the hit</figcaption>
  </figure>
</div>

### Rhythm

Cast again the moment you're able and the next spell comes sooner. Your wand runs hotter with every cast in the chain: sparks fly from the tip, its light burns whiter and a coal glows on it between casts, so your opponent can see the pressure building. Each wand keeps the colour of its last spell for a beat, so one spell runs into the next.

### Flying

Double tap jump to take off and fly anywhere over the map. Boost and the camera rushes back as the world streams past in speed lines and wind. Nobody can cast or block in flight, and any spell that catches a flyer drops them helpless to the ground.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/take-off.jpg' | relative_url }}" alt="A blurred rush of trees and sunlight as the wizard boosts low over the forest" width="1280" height="720" loading="lazy">
    <figcaption>A boost through the trees</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/air-mountains.jpg' | relative_url }}" alt="The wizard flies over pine woods toward a sunlit mountain wall" width="1280" height="720" loading="lazy">
    <figcaption>Over the mountains</figcaption>
  </figure>
</div>

## Playing a match

### Rooms

Rooms are private. Host one, send the code or the invite link to your friends, and everyone works through three steps on the room's stage: a character and a wand, then their spells, then the room. The host picks the world from picture cards (a forest, the plains or the mountains) and the hour and the weather it starts in. The map grows with the number of players. The host can start whenever they like, and is asked first if someone is still choosing. The menus are dark glass edged in gold.

### Modes and bots

A match is a free-for-all or two teams, Frost and Flame. It's played in rounds with one life each, or against the clock, where the fallen come back and the most kills wins. A round runs for two minutes, then a wall of shimmering air closes in on the high ground at the middle of the map and hurts anyone caught outside it. A free-for-all plays a set number of rounds and the most round wins takes it. A team match goes to the first team to win a set number of rounds.

Empty places can be filled with bots, each at one of three difficulties. Easy bots are forgiving to someone in their first matches, and hard ones follow up their hits, use cover and play for their team. Bots play by the same rules as everyone else.

### A match

Everyone spawns apart and goes looking for a fight. The fallen watch their own fall, then spectate the duels still going. At the end everyone sees each player's kills and damage and can save clips of their kills, their deaths, their highlights or the whole match before heading back to the room for a rematch.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/menu.jpg' | relative_url }}" alt="The title screen: a painted wizard and witch trade ice and lightning across a river under autumn trees, with a dark glass panel to host or join a room" width="1280" height="720" loading="lazy">
    <figcaption>The title screen</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/lobby.jpg' | relative_url }}" alt="A full room on its third step: the players down the left, the match settings as chips on the right, and ten characters standing together on a meadow stage" width="1280" height="720" loading="lazy">
    <figcaption>A full room, ready to start</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/team-round.jpg' | relative_url }}" alt="The countdown to round one under red autumn trees, the teams listed at the top left" width="1280" height="720" loading="lazy">
    <figcaption>The countdown to a round</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/results.jpg' | relative_url }}" alt="The results: Frost wins, each player's kills and damage dealt and taken, and the clips' settings beside them" width="1280" height="720" loading="lazy">
    <figcaption>The results and the clips</figcaption>
  </figure>
</div>

## Spells

There are 31 spells in four classes. Before the match each player picks three primaries, a secondary and a signature, and keeps them for the match.

Every spell is of one of eleven elements, fire, ice, lightning, the void, life and steel among them, and gives off its element from the wind-up to the aftermath. Where it lands it explodes in its element's own way: a billowing cloud of flame, steam, dust or mist, a flash that lights the world, chunks of rock or ice bouncing away and a shockwave rolling over the ground. A spell that comes to nothing dies its element's way too. Fire gutters out in smoke, ice turns to glittering dust and the arcane breaks like glass.

### Primaries

- **Fire bolt:** a quick bolt of flame that trails black smoke.
- **Ice shard:** a crack of frost races along the ground, and shards of clear ice erupt round the target.
- **Lightning strike:** a charge gathers over the target's head, then the bolt comes down.
- **Boulder throw:** rocks tear out of the ground round the caster and slam into the target.
- **Light beam:** a ball of light grows at the wand, a disc of light pulses under the target, then a shaft of light breaks through the clouds onto them.
- **Shoot arrow:** an arrow of light from a bow of light hurls the target backwards.
- **Tornado:** a dark funnel full of debris comes down from a storm cloud, whirls the target up and drops them.
- **Drain life:** black tendrils grip the target and drink their life back to the caster.
- **Barrage:** long jade crystals gather over the caster's shoulders and stream at the target.
- **Black hole:** a void grows from a dot in curling fog and lifts nearby enemies into it, and the sky goes black for everyone it holds.
- **Raise dead:** a skeleton claws out of the ground, hunts down an enemy and bursts into bones.
- **Brandish weapon:** a greatsword for a three-swing combo, with a leap to close the gap.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-fire-bolt.jpg' | relative_url }}" alt="A fire bolt streaks past the witch in the stream, trailing orange flame" width="1280" height="720" loading="lazy">
    <figcaption>Fire bolt</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-ice-shard.jpg' | relative_url }}" alt="Shards of clear ice burst up along the path in a flash of cyan light" width="1280" height="720" loading="lazy">
    <figcaption>Ice shard</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-boulder-throw.jpg' | relative_url }}" alt="Two great boulders rise out of the stream on either side of the witch" width="1280" height="720" loading="lazy">
    <figcaption>Boulder throw</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-light-beam.jpg' | relative_url }}" alt="A shaft of golden light falls onto the path in front of the wizard" width="1280" height="720" loading="lazy">
    <figcaption>Light beam</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-shoot-arrow.jpg' | relative_url }}" alt="A streak of golden light flies across the stream past the witch" width="1280" height="720" loading="lazy">
    <figcaption>Shoot arrow</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-tornado.jpg' | relative_url }}" alt="A dark funnel spins down from a storm cloud and lifts the witch into the air" width="1280" height="720" loading="lazy">
    <figcaption>Tornado</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-drain-life.jpg' | relative_url }}" alt="Dark purple tendrils stretch from the wizard's wand toward the witch" width="1280" height="720" loading="lazy">
    <figcaption>Drain life</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-barrage.jpg' | relative_url }}" alt="Jade crystals stream from the wizard toward the witch in a burst of green light" width="1280" height="720" loading="lazy">
    <figcaption>Barrage</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-black-hole.jpg' | relative_url }}" alt="Under a sky turned black, a void ringed in cyan, purple and orange fog holds the witch in its centre" width="1280" height="720" loading="lazy">
    <figcaption>Black hole</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-raise-dead.jpg' | relative_url }}" alt="A skeleton with a glowing violet chest stalks through the stream beside the witch" width="1280" height="720" loading="lazy">
    <figcaption>Raise dead</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-brandish-weapon.jpg' | relative_url }}" alt="The wizard swings a greatsword in a bright white arc" width="1280" height="720" loading="lazy">
    <figcaption>Brandish weapon</figcaption>
  </figure>
</div>

### Secondaries

- **Teleport behind:** appear at the target's back, always out of their sight.
- **Go invisible:** fade to a shimmer that nobody can lock on to.
- **Heal:** mend yourself, or every hurt team-mate nearby on a thread of light.
- **Blind:** darkness closes over the target's view until only a dim spot is left.
- **Fling:** a black tentacle rises beside the target and hurls them across the map.
- **Disable spell:** an orb of void that turns the target's next spell into a harmless firework.
- **Mirror spell:** a shell of clear glass that sends spells back at whoever cast them.
- **Transform:** turns the target into a chicken.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-teleport-behind.jpg' | relative_url }}" alt="In a burst of pink speed lines, the wizard appears right behind the witch in the stream" width="1280" height="720" loading="lazy">
    <figcaption>Teleport behind</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-heal.jpg' | relative_url }}" alt="Green sparks rise round the wizard from a disc of light at his feet" width="1280" height="720" loading="lazy">
    <figcaption>Heal</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-blind.jpg' | relative_url }}" alt="The blinded player's view: darkness everywhere but a small ragged window onto the witch" width="1280" height="720" loading="lazy">
    <figcaption>Blind, from the target&rsquo;s eyes</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-fling.jpg' | relative_url }}" alt="A dark tentacle rises out of the stream and throws the witch high into the air" width="1280" height="720" loading="lazy">
    <figcaption>Fling</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-disable-spell.jpg' | relative_url }}" alt="A ring of violet void flies across the stream from the witch" width="1280" height="720" loading="lazy">
    <figcaption>Disable spell</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-mirror-spell.jpg' | relative_url }}" alt="The wizard stands inside a bubble of clear glass that bends the forest behind it" width="1280" height="720" loading="lazy">
    <figcaption>Mirror spell</figcaption>
  </figure>
</div>

### Signatures

A signature is cast from a meter that fills as you deal damage, take it and make kills, and it reaches across the whole map. As you cast one, your camera swings round to face you between letterbox bars. Only one signature can be loose on the map at a time.

- **Summon meteor:** a meteor falls on every enemy at once and leaves a rainbow hanging in the air.
- **Thunderstorm:** the sky breaks into a storm and lightning hunts down every enemy.
- **Earthquake:** rocks knock flyers out of the sky, then the whole map shakes.
- **Volcanic eruption:** a volcano bursts out of the ground and rains lava bombs under a hellish red sky.
- **Divine call:** a beam of light falls on the caster, who rampages as an untouchable giant.
- **Blizzard:** a white-out that slows every enemy to a crawl, then freezes them solid.
- **Tidal wave:** a towering wave rolls across the whole map and carries off everyone it catches.
- **Stop time:** every enemy freezes for four seconds in a grey world, while the caster's side moves on and its spells land on them.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/sigcam-volcano.jpg' | relative_url }}" alt="Between letterbox bars the camera faces the wizard as embers swirl round him, winding up a volcanic eruption among the pines" width="1280" height="720" loading="lazy">
    <figcaption>A signature&rsquo;s wind-up</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-summon-meteor.jpg' | relative_url }}" alt="A rainbow pours down over the plains where the meteor landed" width="1280" height="720" loading="lazy">
    <figcaption>Summon meteor</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-thunderstorm.jpg' | relative_url }}" alt="Rain sweeps the plains under a dark violet storm as the wizard faces the witch" width="1280" height="720" loading="lazy">
    <figcaption>Thunderstorm</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-earthquake.jpg' | relative_url }}" alt="In a sepia flash, boulders burst out of the plains round the wizard" width="1280" height="720" loading="lazy">
    <figcaption>Earthquake</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-volcanic-eruption.jpg' | relative_url }}" alt="A volcano streaming lava towers over the wizard under a blood-red sky" width="1280" height="720" loading="lazy">
    <figcaption>Volcanic eruption</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-divine-call.jpg' | relative_url }}" alt="A slanting beam of golden light falls across the plains onto the glowing caster" width="1280" height="720" loading="lazy">
    <figcaption>Divine call</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-blizzard.jpg' | relative_url }}" alt="Driving snow and a pale white-out swallow the plains round the wizard" width="1280" height="720" loading="lazy">
    <figcaption>Blizzard</figcaption>
  </figure>
</div>

### Cosmetic spells

Every 30 seconds a random player who isn't in a duel is granted a cosmetic spell, which they hold down to reshape the world for everyone. Cosmetic spells change nothing about the fight.

- **Change time:** spins the clock forward, from afternoon to night and back to morning.
- **Change light:** swings the sun and moon nearer and farther, which floods and dims the world.
- **Change weather:** steps the sky from sun through rain to storm and back.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-change-time.jpg' | relative_url }}" alt="A glowing clock face turns round the wizard as the plains fall into blue night" width="1280" height="720" loading="lazy">
    <figcaption>Change time</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/spell-change-light.jpg' | relative_url }}" alt="A blazing sun hangs low among the trees beside the wizard, flooding the clearing with light" width="1280" height="720" loading="lazy">
    <figcaption>Change light</figcaption>
  </figure>
</div>

## The moment of the hit

The killing hit lands with an impact frame on the caster's screen, and so does every hit of a signature. The world drops for an instant into a stark two-tone picture or a burst of colour, every spell its own, as speed lines rush in on the point of impact and the camera punches in. A setting turns impact frames on for every hit, or off. The duel never pauses for one, and the frame is gone before the next move.

The player who was hit sees a red flash of their own, and an arc round the crosshair shows where a hit came from when they couldn't see the caster. Bodies react with weight. An arrow throws them, a tornado whirls them, a tentacle flings them and a black hole lifts them helpless into it. A big hit throws the whole body, which lands heavily.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/impact-fire-bolt.jpg' | relative_url }}" alt="A fire bolt hit: the forest in black silhouette against a red sky, speed lines converging on a fiery ring" width="1280" height="720" loading="lazy">
    <figcaption>Fire bolt</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/impact-ice-shard.jpg' | relative_url }}" alt="An ice shard hit: a stark black and white frame with an icy flash at its centre" width="1280" height="720" loading="lazy">
    <figcaption>Ice shard</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/impact-lightning-strike.jpg' | relative_url }}" alt="A lightning strike hit: the colours invert to pale pinks and blues as a green bolt lands" width="1280" height="720" loading="lazy">
    <figcaption>Lightning strike</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/impact-boulder-throw.jpg' | relative_url }}" alt="A boulder hit: the scene in sepia, a flash of dust where the rocks struck" width="1280" height="720" loading="lazy">
    <figcaption>Boulder throw</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/impact-light-beam.jpg' | relative_url }}" alt="A light beam hit: the forest splits into flat cream and deep purple" width="1280" height="720" loading="lazy">
    <figcaption>Light beam</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/impact-shoot-arrow.jpg' | relative_url }}" alt="An arrow hit: the trees in gold silhouette round a white flash" width="1280" height="720" loading="lazy">
    <figcaption>Shoot arrow</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/impact-transform.jpg' | relative_url }}" alt="A transform hit: the forest bursts into clashing magenta, green and orange" width="1280" height="720" loading="lazy">
    <figcaption>Transform</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/caught-black-hole.jpg' | relative_url }}" alt="Seen by the player it holds: a black hole's dark core ringed in cyan light and wrapped in orange and purple fog" width="1280" height="720" loading="lazy">
    <figcaption>Caught in a black hole</figcaption>
  </figure>
</div>

## Characters

There are ten characters to choose from (wizard, witch, monk, mystic, scholar, alchemist, warlock, fairy, necromancer and goddess) and six wands to carry. They're cosmetic, and every character casts with the same tells, so a spell reads the same whoever casts it. Casts play over the legs, so you can cast on the run. Robes and hair swing as you move, and hits and falls play out from the side they came from.

Each wand gives off its element from its tip: the ember wand a small flame and rising embers, the frost wand white vapour that falls and lies at your feet, the black wand thin smoke that sinks like ink, the twisted wand loose leaves and petals. The wizard, the witch and two of the wands are free, and the rest come in a single pack. Every spell is free to everyone, and nothing bought changes a duel.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/creator.jpg' | relative_url }}" alt="The character selection: portraits of every character and wand on the left, the wizard standing on the meadow stage with two others" width="1280" height="720" loading="lazy">
    <figcaption>Choosing a character</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/cast-fire-bolt.jpg' | relative_url }}" alt="Eight frames of the wizard casting a fire bolt in a forest meadow, from the wind-up to the bolt flying away" width="1280" height="720" loading="lazy">
    <figcaption>Casting fire bolt</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/cast-boulder-throw.jpg' | relative_url }}" alt="Eight frames of the wizard raising boulders round himself and hurling them" width="1280" height="720" loading="lazy">
    <figcaption>Casting boulder throw</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/cast-summon-meteor.jpg' | relative_url }}" alt="Eight frames of the wizard raising a pillar of light overhead, then throwing it down" width="1280" height="720" loading="lazy">
    <figcaption>Casting summon meteor</figcaption>
  </figure>
</div>

## The world

### Three biomes

Matches are fought in one of three worlds, each in three sizes. The forest has a winding river, fords and the ocean along one side. The plains are open rolling fields with a hill at the middle, hedges, copses and a pond. The mountains are a valley that climbs to two sunlit walls of ridges, ledges and cliffs, through pine woods and alpine meadows up to a snowfield and a boulder field, with mist on the peaks. Every spawn has the same cover, and bushes hide whoever stands in them. Nobody ever sees the edge of the map, which fades into mountain walls, the sea or fields that go on into the haze.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/air-forest.jpg' | relative_url }}" alt="The wizard flies over the forest's red and green trees toward the river mouth and the sea" width="1280" height="720" loading="lazy">
    <figcaption>The forest</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/biome-plains.jpg' | relative_url }}" alt="The plains from the air: rolling green fields crossed by tracks, scattered trees and a pond" width="1280" height="720" loading="lazy">
    <figcaption>The plains</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/biome-mountains.jpg' | relative_url }}" alt="The mountains from the air: pine woods and tracks climbing a valley to a sunlit mountain wall" width="1280" height="720" loading="lazy">
    <figcaption>The mountains</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/wade.jpg' | relative_url }}" alt="The wizard wades waist deep in clear turquoise water toward a sandy bank" width="1280" height="720" loading="lazy">
    <figcaption>Wading a ford</figcaption>
  </figure>
</div>

### A living ground

Dense grass grows in patches of different kinds (short lawn, tall meadow grass with seed heads and pale dry tufts) with drifts of daisies, poppies and lupins among them. Every plant parts round a player's feet, and leaves rustle as bodies pass through them. Grass and flowers lie flat round every tell on the ground, so they never hide a spell. Mist lies low on the water and deep in the valleys.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/meadow.jpg' | relative_url }}" alt="A sunny meadow of dense, golden-green grass rolling away under a blue sky" width="1280" height="720" loading="lazy">
    <figcaption>A meadow on the plains</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/hour-17.jpg' | relative_url }}" alt="The wizard faces the witch across a stream on a forest path in warm afternoon light" width="1280" height="720" loading="lazy">
    <figcaption>Afternoon on the forest path</figcaption>
  </figure>
</div>

### Time of day

A match starts in the late afternoon unless the host picks another hour. The clock runs at an hour every three minutes, so a long match goes on into dusk and the night. The sky, the light, the fog and the colour of the whole picture follow the hour. As the sun sets a painted night sky fades in, with twinkling stars and the violet band of the galaxy, and it shows in the water.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/hour-19.jpg' | relative_url }}" alt="The same duel at dusk, the forest steeped in deep magenta" width="1280" height="720" loading="lazy">
    <figcaption>Dusk</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/hour-20-5.jpg' | relative_url }}" alt="The same duel under the first night sky, a violet band of stars over the trees" width="1280" height="720" loading="lazy">
    <figcaption>Nightfall</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/hour-23.jpg' | relative_url }}" alt="The same duel at midnight under a deep blue, star-filled sky" width="1280" height="720" loading="lazy">
    <figcaption>Midnight</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/hour-6.jpg' | relative_url }}" alt="The same duel at dawn, the forest glowing peach and gold in hazy light" width="1280" height="720" loading="lazy">
    <figcaption>Dawn</figcaption>
  </figure>
</div>

### Weather

The weather drifts on its own between sun, cloud, rain and storm, and everyone sees the same sky. Rain falls in depth, wets the ground and gathers in puddles. A storm brings gusting wind that bends the trees and lightning on the horizon. The blizzard, a pale white-out of driving snow, belongs to its spell alone. Like the time of day, the weather never changes the rules and never gets so dark that a spell can't be read.

<div class="shot-gallery">
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/weather-cloud.jpg' | relative_url }}" alt="The same duel under a sky of broken white cloud" width="1280" height="720" loading="lazy">
    <figcaption>Cloud</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/weather-rain.jpg' | relative_url }}" alt="The same duel in grey-blue rain" width="1280" height="720" loading="lazy">
    <figcaption>Rain</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/weather-storm.jpg' | relative_url }}" alt="The same duel in a slate-violet storm, mist rising off the stream" width="1280" height="720" loading="lazy">
    <figcaption>Storm</figcaption>
  </figure>
  <figure>
    <img src="{{ '/assets/img/projects/wand-and-wit/weather-blizzard.jpg' | relative_url }}" alt="The same duel lost in a pale blizzard, snow streaking past" width="1280" height="720" loading="lazy">
    <figcaption>Blizzard</figcaption>
  </figure>
</div>

## Sound

There's no music, and the sound is the fight and the world. Every character speaks their incantations in a voice of their own, timed so the last word lands as the spell leaves the wand, and groans in it as they fall. A spell aimed at you has its own warning. Everyone else's spells are heard where they happen, quieter with distance and behind cover. Footsteps change with the ground underfoot, thunder follows its lightning, and the wind, the rain, the leaves and the water follow the weather. An impact frame holds the world's sound along with its picture.
