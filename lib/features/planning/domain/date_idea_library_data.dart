// The built-in date idea library's content (owner 2026-12-07): ideas a
// couple browses, searches and likes. Kept to plain, warm, short copy.
import 'date_idea_library.dart';

const dateIdeaLibrary = <DateIdea>[
  DateIdea(
    key: 'beach_day',
    title: 'Beach day',
    section: DateIdeaSection.outdoors,
    about:
        'A whole day by the water with nowhere else to be. Salt air and sand slow you both down.',
    activities: [
      'Pack a picnic and a speaker',
      "Build a sandcastle and judge each other's",
      'Swim, then nap under an umbrella',
      'Stay for the sunset',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'hiking',
    title: 'Hiking',
    section: DateIdeaSection.outdoors,
    about:
        'Pick a trail and walk it side by side. Time on your feet gives you room to talk properly.',
    activities: [
      'Choose a trail that suits you both',
      'Bring water and snacks to share',
      'Stop at the best view for photos',
      'Swap stories on the way back',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'zoo',
    title: 'Zoo',
    section: DateIdeaSection.outdoors,
    about:
        'Wander past the animals like kids again. It is easy to laugh together when a monkey steals the show.',
    activities: [
      'Pick your favourite animal each',
      'Guess what each animal is thinking',
      'Share a snack by the pond',
      'Take a silly photo at the gift shop',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'picnic_in_the_park',
    title: 'Picnic in the park',
    section: DateIdeaSection.outdoors,
    about:
        'Spread a cloth under a tree and eat slowly. Simple food outside feels like a small holiday.',
    activities: [
      'Pack food you both love',
      'Bring a blanket and a ball',
      'Put your phones away for an hour',
      'Lie back and name shapes in the clouds',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'sunset_walk',
    title: 'Sunset walk',
    section: DateIdeaSection.outdoors,
    about:
        'Walk as the day cools and the sky changes colour. It is a gentle way to end the day together.',
    activities: [
      'Pick a route with a good view',
      'Hold hands and walk slowly',
      'Tell each other the best part of your day',
      'Take one photo of the sky',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'stargazing',
    title: 'Stargazing',
    section: DateIdeaSection.outdoors,
    about:
        'Find a dark spot and look up together. Feeling small under the sky makes your talk go deeper.',
    activities: [
      'Bring a mat and a light blanket',
      'Find the brightest star and name it',
      'Share a wish each',
      'Stay till you spot a shooting star',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'fishing',
    title: 'Fishing',
    section: DateIdeaSection.outdoors,
    about:
        'Sit by the water with a line in and no hurry. Quiet waiting is good for easy conversation.',
    activities: [
      'Pick a calm spot by a river or lake',
      'Bring snacks and cold drinks',
      'See who catches the first fish',
      'Cook the catch if you can',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'botanical_garden',
    title: 'Botanical garden',
    section: DateIdeaSection.outdoors,
    about:
        'Stroll through paths of flowers and unusual trees. It is calm, pretty and easy on the budget.',
    activities: [
      'Find the strangest plant you can',
      'Sit on a bench and people-watch',
      'Take photos of each other among the flowers',
      'Pick a plant to grow at home',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'bike_ride',
    title: 'Bike ride',
    section: DateIdeaSection.outdoors,
    about:
        'Cycle somewhere you have never been. Moving side by side keeps you both in the same rhythm.',
    activities: [
      'Plan a loop with a stop for a drink',
      'Race to the next corner',
      'Ride slowly and chat',
      'Stop at a view for a rest',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'sunrise_watch',
    title: 'Sunrise watch',
    section: DateIdeaSection.outdoors,
    about:
        'Get up early and watch the day begin together. A quiet start like this stays in your memory.',
    activities: [
      'Pick a spot with a clear horizon',
      'Bring a warm drink and a blanket',
      'Say what you hope for the day',
      'Have breakfast afterwards',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'bird_watching',
    title: 'Bird watching',
    section: DateIdeaSection.outdoors,
    about:
        'Slow down and spot birds in a park or garden. Noticing small things together is a calm way to connect.',
    activities: [
      'Bring a notebook to log what you see',
      'Give each bird a funny name',
      'Sit still and listen for calls',
      'Compete for the rarest sighting',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'plant_something_together',
    title: 'Plant something together',
    section: DateIdeaSection.outdoors,
    about:
        'Plant a seed, a tree or a pot of herbs that you two look after. Watching it grow gives you a shared project.',
    activities: [
      'Choose a plant you can both enjoy',
      'Dig and pot it together',
      'Pick a name for it',
      'Set a day each week to water it',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'lakeside_stroll',
    title: 'Lakeside stroll',
    section: DateIdeaSection.outdoors,
    about:
        'Follow the edge of a lake, river or lagoon at an easy pace. Water makes people unwind.',
    activities: [
      'Walk the full loop',
      'Skip stones',
      'Find a bench to sit on',
      'Share a cold drink at the end',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'bowling',
    title: 'Bowling',
    section: DateIdeaSection.active,
    about:
        'A few rounds of friendly competition with plenty of laughs. Nobody is good at it, and that is the fun.',
    activities: [
      'Make up silly team names',
      'Bet a small prize on the winner',
      'Try a trick shot each',
      'Celebrate every strike with a dance',
    ],
    tags: {DateIdeaTag.evening, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'ice_skating',
    title: 'Ice skating',
    section: DateIdeaSection.active,
    about:
        'Hold on, wobble and laugh as you glide around the rink. Helping each other stay upright builds trust.',
    activities: [
      'Hold hands for the first lap',
      'Race one lap each',
      'Take a break with a hot drink',
      'Try to skate backwards',
    ],
    tags: {DateIdeaTag.evening, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'dance_class',
    title: 'Dance class',
    section: DateIdeaSection.active,
    about:
        'Learn a few steps together from someone who knows how. Moving in time is a lovely way to connect.',
    activities: [
      'Sign up for a beginner class',
      'Laugh at your own mistakes',
      'Practise the steps at home',
      'Pick a song to dance to',
    ],
    tags: {DateIdeaTag.evening, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'swim_together',
    title: 'Swim together',
    section: DateIdeaSection.active,
    about:
        'Spend an afternoon in the pool, the sea or a river. It is a cool, easy way to play and exercise.',
    activities: [
      'Race each other one length',
      'Play a splash game',
      'Float and chat',
      'Dry off with a cold snack',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'badminton_or_tennis',
    title: 'Badminton or tennis',
    section: DateIdeaSection.active,
    about:
        'Hit a ball back and forth and keep a friendly score. A little rivalry keeps things lively.',
    activities: [
      'Rally for as long as you can',
      'Play first to ten points',
      'Switch sides to even things out',
      'Loser buys the cold drinks',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'morning_run',
    title: 'Morning run',
    section: DateIdeaSection.active,
    about:
        'Run or jog at the same easy pace before the day starts. You finish feeling good and having done it together.',
    activities: [
      'Pick a flat, simple route',
      'Set a pace you both enjoy',
      'Walk to cool down',
      'Stretch and have breakfast after',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'yoga_together',
    title: 'Yoga together',
    section: DateIdeaSection.active,
    about:
        'Follow a gentle yoga routine side by side. It stretches your body and slows your mind.',
    activities: [
      'Roll out two mats or towels',
      'Follow a beginner video',
      'Try a partner pose',
      'Finish with a few quiet minutes',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome},
  ),
  DateIdea(
    key: 'mini_golf',
    title: 'Mini golf',
    section: DateIdeaSection.active,
    about:
        'Putt through silly obstacles and keep score. It is cheap, funny and easy for anyone.',
    activities: [
      'Name your balls',
      'Give each other a handicap',
      'Take a trick shot on the last hole',
      'Winner picks the dessert',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'rock_climbing',
    title: 'Rock climbing',
    section: DateIdeaSection.active,
    about:
        'Try an indoor climbing wall and cheer each other on. Trusting each other on the rope builds closeness.',
    activities: [
      'Book a beginner session',
      'Pick a route each',
      'Cheer from the ground',
      'Share a snack when you are done',
    ],
    tags: {DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'football_kickabout',
    title: 'Football kickabout',
    section: DateIdeaSection.active,
    about:
        'Kick a ball around an open field or street. Simple play, with room for friendly competition.',
    activities: [
      'Take penalties against each other',
      'Play two-touch passing',
      'Set up goals with shoes',
      'Shake hands and call it a draw',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'roller_skating',
    title: 'Roller skating',
    section: DateIdeaSection.active,
    about:
        'Strap on skates and roll around a rink or smooth path. It feels playful and a little bit nostalgic.',
    activities: [
      'Hold hands for the first lap',
      'Pick a throwback playlist',
      'Try a spin',
      'Reward yourselves with a snack',
    ],
    tags: {DateIdeaTag.evening, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'couples_workout',
    title: 'Couples workout',
    section: DateIdeaSection.active,
    about:
        'Do a short home workout together and push each other along. Sweating side by side is a quiet kind of teamwork.',
    activities: [
      'Pick five simple exercises',
      'Count reps for each other',
      'Do a plank challenge',
      'Cool down with water and a stretch',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome},
  ),
  DateIdea(
    key: 'walk_and_talk',
    title: 'Walk and talk',
    section: DateIdeaSection.active,
    about:
        'Go for a long brisk walk with no destination. Walking makes talking easier, especially about big things.',
    activities: [
      'Pick a neighbourhood you do not know',
      'Leave your phones in your pockets',
      'Ask each other one big question',
      'End at a snack spot',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'video_games',
    title: 'Video games',
    section: DateIdeaSection.games,
    about:
        'Pick a game you can play together, as a team or as rivals. Winning and losing together makes for good stories.',
    activities: [
      'Choose a co-op game',
      'Have a quick rematch',
      'Let the loser pick the snacks',
      'Teach each other a new game',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'puzzle_games',
    title: 'Puzzle games',
    section: DateIdeaSection.games,
    about:
        'Work on riddles, brain teasers or logic puzzles side by side. Solving problems together feels good.',
    activities: [
      'Pick a puzzle book or app',
      'Race to solve one each',
      'Make up riddles for each other',
      'Celebrate every hard one you crack',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'game_night',
    title: 'Game night',
    section: DateIdeaSection.games,
    about:
        'Clear the table and play your favourite games. It is easy, cheap and always gets you laughing.',
    activities: [
      'Pick three games to rotate',
      'Keep a running score',
      'Set a silly prize',
      'Make snacks to share',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.evening, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'card_tournament',
    title: 'Card tournament',
    section: DateIdeaSection.games,
    about:
        'Play a few card games and keep a scoreboard across them. Small stakes make it exciting.',
    activities: [
      'Play three different card games',
      'Keep a scoreboard on paper',
      'Set a prize for the winner',
      'Teach each other a game',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'trivia_night',
    title: 'Trivia night',
    section: DateIdeaSection.games,
    about:
        'Quiz each other on topics you know and topics you do not. You learn what the other one knows.',
    activities: [
      'Write ten questions each',
      'Make a category for each other',
      'Keep score',
      'Loser does the dishes',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'scavenger_hunt',
    title: 'Scavenger hunt',
    section: DateIdeaSection.games,
    about:
        'Hide clues for each other around the house or neighbourhood. The chase is half the fun.',
    activities: [
      'Write five clues each',
      'Hide a small prize at the end',
      'Time each other',
      'Swap and go again',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'escape_room',
    title: 'Escape room',
    section: DateIdeaSection.games,
    about:
        'Work together to crack puzzles before the clock runs out. It shows how well you think as a pair.',
    activities: [
      'Book a room that suits beginners',
      'Split up the puzzles',
      'Share your ideas out loud',
      'Talk about it afterwards',
    ],
    tags: {DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'arcade_visit',
    title: 'Arcade visit',
    section: DateIdeaSection.games,
    about:
        'Spend an afternoon on classic arcade games and prizes. Pure play with nothing to prove.',
    activities: [
      'Set a token budget each',
      'Race at a game',
      'Try to win a silly prize',
      'Share one big snack',
    ],
    tags: {DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'charades',
    title: 'Charades',
    section: DateIdeaSection.games,
    about:
        "Act out words with no sound and guess each other's. You will be laughing within minutes.",
    activities: [
      'Write words on small papers',
      'Set a one minute timer',
      'Act out a film or a song',
      'Try to make each other laugh',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'ludo_night',
    title: 'Ludo night',
    section: DateIdeaSection.games,
    about:
        'Play a classic board game you both know from childhood. Friendly cheating is encouraged.',
    activities: [
      'Roll for who starts',
      'Set a small prize',
      'Play a second round',
      'Tell childhood game stories',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'draw_and_guess',
    title: 'Draw and guess',
    section: DateIdeaSection.games,
    about:
        'Take turns drawing and guessing what it is. Bad drawings are what make it good.',
    activities: [
      'Write ideas on small papers',
      'Draw for thirty seconds',
      'Try with your weaker hand',
      'Keep the best drawings',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'jigsaw_puzzle',
    title: 'Jigsaw puzzle',
    section: DateIdeaSection.games,
    about:
        'Spend an evening on a big jigsaw. You work on one thing together, and it ends with something to see.',
    activities: [
      'Sort the edge pieces first',
      'Share a pot of tea',
      'Put on some music',
      'Frame it if you love it',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'word_games',
    title: 'Word games',
    section: DateIdeaSection.games,
    about:
        'Play Scrabble, word chains or any word game. It is quiet and clever, and a good excuse to talk.',
    activities: [
      'Play a round of Scrabble',
      'Try word chains in the car',
      'Invent a new word and its meaning',
      'Pick a theme for each round',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'oware_or_draughts',
    title: 'Oware or draughts',
    section: DateIdeaSection.games,
    about:
        'Play a classic strategy game across a board. Thinking in silence next to each other is a nice kind of closeness.',
    activities: [
      'Set up the board with snacks',
      'Play best of three',
      'Let each other take back one move',
      'Teach the rules to a friend later',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome},
  ),
  DateIdea(
    key: 'movie_night_at_home',
    title: 'Movie night at home',
    section: DateIdeaSection.home,
    about:
        'Pick a film, dim the lights and settle in. It is easy and comfortable, and always a good evening.',
    activities: [
      'Take turns choosing the film',
      'Make popcorn or other snacks',
      'Set up pillows and blankets',
      'Talk about the ending',
    ],
    tags: {
      DateIdeaTag.free,
      DateIdeaTag.atHome,
      DateIdeaTag.evening,
      DateIdeaTag.rainyDay,
    },
  ),
  DateIdea(
    key: 'blanket_fort',
    title: 'Blanket fort',
    section: DateIdeaSection.home,
    about:
        'Build a fort from blankets and cushions and hide in it. You get to be kids again.',
    activities: [
      'Use chairs and sheets for the frame',
      'Add fairy lights if you have them',
      'Bring in snacks and pillows',
      'Read or watch something inside',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'breakfast_in_bed',
    title: 'Breakfast in bed',
    section: DateIdeaSection.home,
    about:
        'Make breakfast and bring it to the bed. A slow start makes the whole day feel kinder.',
    activities: [
      'Cook something simple but special',
      'Add flowers or a note',
      'Eat slowly and talk',
      'Skip your phones until you are done',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'candlelit_dinner_at_home',
    title: 'Candlelit dinner at home',
    section: DateIdeaSection.home,
    about:
        'Set the table properly, light candles and cook a good meal. Making an effort at home feels special.',
    activities: [
      'Plan a menu for two',
      'Set the table with care',
      'Play soft music',
      'Share one thing you are grateful for',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'photo_album_night',
    title: 'Photo album night',
    section: DateIdeaSection.home,
    about:
        'Look through old photos and remember good times. Seeing how far you have come feels warm.',
    activities: [
      'Pick your favourite photo each',
      'Tell the story behind each one',
      'Choose a few to print',
      'Add a new photo of tonight',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'indoor_picnic',
    title: 'Indoor picnic',
    section: DateIdeaSection.home,
    about:
        'Spread a cloth on the floor and eat like you are outside. Rain cannot cancel this one.',
    activities: [
      'Lay out a cloth or a blanket',
      'Make finger food',
      'Play some music',
      'Pretend you are on holiday',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'karaoke_at_home',
    title: 'Karaoke at home',
    section: DateIdeaSection.home,
    about:
        'Sing your favourite songs as badly or as well as you like. It is a great way to be silly together.',
    activities: [
      'Find lyrics videos online',
      'Make a playlist of duets',
      'Pick a song for each other',
      'Give each other a score',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'bake_together',
    title: 'Bake together',
    section: DateIdeaSection.home,
    about:
        'Bake a cake, bread or biscuits from scratch. The kitchen smells wonderful and you get something to share.',
    activities: [
      'Pick a recipe you have not tried',
      'Divide up the steps',
      'Decorate it together',
      'Share a slice with a neighbour',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'read_together',
    title: 'Read together',
    section: DateIdeaSection.home,
    about:
        'Sit side by side and read, or read aloud to each other. It is a calm way to be close.',
    activities: [
      'Pick one book to read aloud',
      'Swap pages',
      'Share a favourite line',
      'Make tea or a warm drink',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'series_marathon',
    title: 'Series marathon',
    section: DateIdeaSection.home,
    about:
        'Pick a show and watch several episodes in a row. Having something you both follow gives you something to talk about.',
    activities: [
      'Choose a new series together',
      'Prep snacks in advance',
      'Pause to guess what happens',
      'Plan the next evening to continue',
    ],
    tags: {
      DateIdeaTag.free,
      DateIdeaTag.atHome,
      DateIdeaTag.evening,
      DateIdeaTag.rainyDay,
    },
  ),
  DateIdea(
    key: 'music_swap_night',
    title: 'Music swap night',
    section: DateIdeaSection.home,
    about:
        'Take turns playing songs that matter to you and say why. You learn a lot about each other through music.',
    activities: [
      'Choose five songs each',
      'Explain what each one means to you',
      'Make a shared playlist',
      'Dance to the best one',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'dream_home_planning',
    title: 'Dream home planning',
    section: DateIdeaSection.home,
    about:
        'Describe the home you would love to share one day and sketch it. It is a gentle way to talk about the future.',
    activities: [
      'Draw a rough floor plan',
      'Pick colours and furniture',
      'Decide where the garden goes',
      'Save a list of your top ideas',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'slow_morning_in',
    title: 'Slow morning in',
    section: DateIdeaSection.home,
    about:
        'Stay in, sleep a little later and do nothing in particular. Rest together is a gift in a busy week.',
    activities: [
      'Make a long breakfast',
      'Read or listen to music',
      'Stay in your pyjamas',
      'Go for a short walk if you feel like it',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'art_class',
    title: 'Art class',
    section: DateIdeaSection.creative,
    about:
        'Learn to draw or paint with a teacher guiding you. You see each other try something new.',
    activities: [
      'Pick a beginner class',
      'Paint the same thing and compare',
      'Frame your favourite piece',
      'Hang it at home',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'write_poems',
    title: 'Write poems',
    section: DateIdeaSection.creative,
    about:
        'Write a short poem for each other and read it aloud. Even clumsy words from the heart mean a lot.',
    activities: [
      'Pick a theme or a memory',
      'Write for ten minutes',
      'Read yours out loud',
      'Keep them in a shared notebook',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'paint_together',
    title: 'Paint together',
    section: DateIdeaSection.creative,
    about:
        'Set up paper and paints and make something side by side. There is no right or wrong here.',
    activities: [
      'Paint the same view and compare',
      'Try painting with your eyes closed',
      'Hang your pieces on the wall',
      'Add dates to them',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'pottery_class',
    title: 'Pottery class',
    section: DateIdeaSection.creative,
    about:
        'Get your hands dirty shaping clay on a wheel or by hand. You will end up with something you made together.',
    activities: [
      'Book a beginner class',
      'Make a mug for each other',
      'Laugh at the wobbly ones',
      'Collect them once fired',
    ],
    tags: {DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'photo_walk',
    title: 'Photo walk',
    section: DateIdeaSection.creative,
    about:
        'Walk around with a camera or phone and take pictures of what catches your eye. You see how the other sees the world.',
    activities: [
      'Pick a theme like doors or colours',
      'Take turns choosing subjects',
      'Take a portrait of each other',
      'Pick your top three at the end',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'write_a_song',
    title: 'Write a song',
    section: DateIdeaSection.creative,
    about:
        'Write the words, or a tune, for a song that is just yours. It does not need to be good to be special.',
    activities: [
      'Choose a topic that matters to you',
      'Write a chorus together',
      'Hum a melody',
      'Record it on your phone',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'scrapbook',
    title: 'Scrapbook',
    section: DateIdeaSection.creative,
    about:
        'Cut, stick and write memories into a book. It becomes something you can keep for years.',
    activities: [
      'Gather photos and tickets',
      'Write a line under each',
      'Decorate the pages',
      'Leave the last pages blank for later',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'diy_gift',
    title: 'DIY gift',
    section: DateIdeaSection.creative,
    about:
        'Make a small gift for someone you both love. Making it together is a gift in itself.',
    activities: [
      'Pick someone to surprise',
      'Choose something easy to make',
      'Write a card together',
      'Hide it until the day',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'learn_an_instrument',
    title: 'Learn an instrument',
    section: DateIdeaSection.creative,
    about:
        'Pick up a guitar, keyboard or drum and learn a simple song together. Learning from scratch is easier when you are not alone.',
    activities: [
      'Find a beginner tutorial',
      'Learn one simple song',
      'Take turns playing and singing',
      'Play it for a friend later',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'make_a_short_film',
    title: 'Make a short film',
    section: DateIdeaSection.creative,
    about:
        'Film a little story on your phones. Planning and acting it together is a lot of fun.',
    activities: [
      'Write a short story with a twist',
      'Assign roles',
      'Film in a few takes',
      'Watch it with popcorn',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'sketch_each_other',
    title: 'Sketch each other',
    section: DateIdeaSection.creative,
    about:
        "Draw each other's portraits, however they turn out. Looking carefully at someone is a kind of care.",
    activities: [
      'Sit facing each other',
      'Draw for ten minutes',
      'Swap and compare',
      'Keep the sketches',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome},
  ),
  DateIdea(
    key: 'bead_making',
    title: 'Bead making',
    section: DateIdeaSection.creative,
    about:
        'String beads into bracelets or necklaces for each other. Small hands-on work lets you chat without pressure.',
    activities: [
      'Choose colours for each other',
      'Pick a meaning for each colour',
      'Swap the finished pieces',
      'Wear them out',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'tie_dye_day',
    title: 'Tie-dye day',
    section: DateIdeaSection.creative,
    about:
        'Dye old cloth or tops in bright patterns. You will be surprised by how each one turns out.',
    activities: [
      'Pick plain cotton items',
      'Fold and tie in different ways',
      'Open them up together',
      'Hang them to dry',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'try_a_new_restaurant',
    title: 'Try a new restaurant',
    section: DateIdeaSection.food,
    about:
        'Pick somewhere neither of you has been and order something you do not usually eat. It is a small adventure over dinner.',
    activities: [
      'Choose a cuisine you have not tried',
      'Order one dish each to share',
      'Rate the meal out of ten',
      'Decide if you will come back',
    ],
    tags: {DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'cook_something_new_together',
    title: 'Cook something new together',
    section: DateIdeaSection.food,
    about:
        'Choose a recipe you have never made and cook it side by side. Sharing the work makes the meal taste better.',
    activities: [
      'Pick a recipe and shop for it',
      'Split the cooking jobs',
      'Taste as you go',
      'Eat by candlelight',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'street_food_crawl',
    title: 'Street food crawl',
    section: DateIdeaSection.food,
    about:
        'Walk from stall to stall and try a bite at each. It is cheap, tasty and a good way to see your town.',
    activities: [
      'Set a small budget each',
      'Try something you cannot name',
      'Rate each stop',
      'Finish with something sweet',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'market_trip_and_cook',
    title: 'Market trip and cook',
    section: DateIdeaSection.food,
    about:
        'Shop at a local market together, then cook with what you bought. Choosing fresh food together is a pleasure.',
    activities: [
      'Pick three ingredients each',
      'Haggle together',
      'Plan the meal on the way home',
      'Cook and eat it that evening',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'wine_tasting',
    title: 'Wine tasting',
    section: DateIdeaSection.food,
    about:
        'Taste a few wines or juices and talk about what you notice. Slowing down to taste makes the evening feel special.',
    activities: [
      'Pick three to try',
      'Describe each flavour',
      'Pair them with snacks',
      'Choose a favourite',
    ],
    tags: {DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'pizza_from_scratch',
    title: 'Pizza from scratch',
    section: DateIdeaSection.food,
    about:
        'Make dough, roll it out and pile on toppings. Everyone gets exactly the pizza they want.',
    activities: [
      'Make the dough together',
      'Pick toppings for each other',
      'Bake and compare',
      'Share a slice with a neighbour',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'dessert_crawl',
    title: 'Dessert crawl',
    section: DateIdeaSection.food,
    about:
        'Skip dinner and go from one sweet treat to the next. It is playful and a little bit rebellious.',
    activities: [
      'Pick three sweet places',
      'Share one dessert at each',
      'Rate them',
      'Choose your overall winner',
    ],
    tags: {DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'coffee_or_tea_date',
    title: 'Coffee or tea date',
    section: DateIdeaSection.food,
    about:
        'Pick a cosy cafe and sit with a hot drink for as long as you like. No rush, just time to talk.',
    activities: [
      'Pick a place neither of you knows',
      'Order something new',
      'Ask each other three questions',
      'Leave your phones in your bags',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'ice_cream_run',
    title: 'Ice cream run',
    section: DateIdeaSection.food,
    about:
        'Walk to your favourite ice cream spot and take your treats somewhere nice. It is cheap, sweet and always a good time.',
    activities: [
      'Try a flavour you have never tried',
      'Swap scoops halfway',
      'Find a bench to sit on',
      'Walk home slowly',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'backyard_cookout',
    title: 'Backyard cookout',
    section: DateIdeaSection.food,
    about:
        'Grill, fry or roast something outside and eat it fresh. Cooking outdoors makes it feel like a party for two.',
    activities: [
      'Choose what to grill',
      'Prep sides together',
      'Eat outside as it gets dark',
      'Share the cleanup',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'brunch_date',
    title: 'Brunch date',
    section: DateIdeaSection.food,
    about:
        'Meet late morning for a long, relaxed meal. It is a nice middle ground between breakfast and lunch.',
    activities: [
      'Pick a spot with a good menu',
      'Order to share',
      'Linger over a second drink',
      'Take a walk afterwards',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'cooking_class',
    title: 'Cooking class',
    section: DateIdeaSection.food,
    about:
        'Join a class and learn a new dish from a cook. You leave with a new skill and a full stomach.',
    activities: [
      'Choose a dish from another culture',
      'Work as a team',
      "Taste each other's work",
      'Cook it again at home',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'cook_each_others_favourite',
    title: "Cook each other's favourite",
    section: DateIdeaSection.food,
    about:
        'Each of you cooks the dish the other loves most. It shows you pay attention to what matters to them.',
    activities: [
      'Ask for the recipe and the story',
      'Cook in the same kitchen',
      'Serve each other',
      'Say what you liked best',
    ],
    tags: {DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'fresh_juice_taste_test',
    title: 'Fresh juice taste test',
    section: DateIdeaSection.food,
    about:
        'Blend or squeeze different fruits and try combinations. It is healthy, colourful and easy.',
    activities: [
      'Buy five fruits you like',
      'Mix new combinations',
      'Name each one',
      'Vote for the best',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'museum_visit',
    title: 'Museum visit',
    section: DateIdeaSection.culture,
    about:
        'Spend an afternoon looking at things from the past. You will find something to talk about in every room.',
    activities: [
      'Pick a museum neither of you has visited',
      'Choose one favourite piece each',
      'Guess the story behind an object',
      'Have a snack afterwards',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'art_gallery',
    title: 'Art gallery',
    section: DateIdeaSection.culture,
    about:
        'Walk through a gallery and say what you see in each piece. You will learn how the other thinks.',
    activities: [
      'Pick a piece you both like',
      'Pick one you both dislike',
      'Guess what the artist meant',
      'Buy a small print',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'live_music',
    title: 'Live music',
    section: DateIdeaSection.culture,
    about:
        'Go and hear a band, a singer or a choir in person. Sharing a live moment is hard to beat.',
    activities: [
      'Find a local show',
      'Arrive early for a good spot',
      'Sing along to what you know',
      'Talk about your favourite song after',
    ],
    tags: {DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'theatre_show',
    title: 'Theatre show',
    section: DateIdeaSection.culture,
    about:
        'See a play, a musical or a dance performance. Dressing up and watching a story live feels like an occasion.',
    activities: [
      'Pick a show that suits you both',
      'Dress up a little',
      'Share a snack at the interval',
      'Discuss the characters after',
    ],
    tags: {DateIdeaTag.evening, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'history_walk',
    title: 'History walk',
    section: DateIdeaSection.culture,
    about:
        'Walk through the old part of your town and read its stories. You will see familiar places in a new way.',
    activities: [
      'Find a map or a guide online',
      'Stop at each old building',
      'Take a photo at every stop',
      'Look up one story more afterwards',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'bookshop_browse',
    title: 'Bookshop browse',
    section: DateIdeaSection.culture,
    about:
        'Wander through a bookshop and choose a book for each other. A gift of a book says you know them.',
    activities: [
      'Set a small budget',
      'Choose a book for each other',
      'Read the first page aloud',
      'Have a drink after',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'learn_a_language',
    title: 'Learn a language',
    section: DateIdeaSection.culture,
    about:
        'Learn a few phrases in a language you both want to learn. You get to practise on each other.',
    activities: [
      'Pick a language',
      'Learn ten useful words',
      'Quiz each other',
      'Use them all week',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'documentary_night',
    title: 'Documentary night',
    section: DateIdeaSection.culture,
    about:
        'Watch a documentary on a topic you know little about. You will have plenty to talk about afterwards.',
    activities: [
      'Take turns choosing the topic',
      'Pause to share what surprised you',
      'Look up one thing it mentioned',
      'Decide what to watch next',
    ],
    tags: {
      DateIdeaTag.free,
      DateIdeaTag.atHome,
      DateIdeaTag.evening,
      DateIdeaTag.rainyDay,
    },
  ),
  DateIdea(
    key: 'open_mic_night',
    title: 'Open mic night',
    section: DateIdeaSection.culture,
    about:
        'Go to an open mic and listen to local talent. It is lively and cheap, and anything can happen.',
    activities: [
      'Find a venue near you',
      'Pick a favourite act',
      'Cheer loudly',
      'Dare each other to perform',
    ],
    tags: {DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'local_festival',
    title: 'Local festival',
    section: DateIdeaSection.culture,
    about:
        'Visit a festival, fair or parade in your area. Joining in with a crowd makes you feel part of something.',
    activities: [
      'Look up what is on this month',
      'Try the festival food',
      'Dance a little',
      'Take a group photo',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'heritage_site_visit',
    title: 'Heritage site visit',
    section: DateIdeaSection.culture,
    about:
        'Visit a historic place, castle or monument near you. Understanding where you come from adds depth to your day.',
    activities: [
      'Read a short history before you go',
      'Join a guided tour if there is one',
      'Take a photo at the entrance',
      'Talk about what you learned',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'library_afternoon',
    title: 'Library afternoon',
    section: DateIdeaSection.culture,
    about:
        'Spend a quiet afternoon among the shelves and pick something new. It is free and calming.',
    activities: [
      'Choose a book for each other',
      'Read side by side',
      'Find a topic neither of you knows',
      'Borrow something to read together',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'attend_a_talk',
    title: 'Attend a talk',
    section: DateIdeaSection.culture,
    about:
        'Go to a free talk, lecture or workshop on a topic that interests you. Learning together gives you new things to share.',
    activities: [
      'Look up local events',
      'Pick a topic you do not know',
      'Ask one question',
      'Chat about it over a drink',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'spa_day',
    title: 'Spa day',
    section: DateIdeaSection.relax,
    about:
        'Spend a day being pampered at a spa or salon. Rest and care for each other recharges you both.',
    activities: [
      'Book a massage or facial',
      'Soak in the pool or sauna',
      'Wear your comfiest clothes',
      'Stay for lunch afterwards',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.rainyDay},
  ),
  DateIdea(
    key: 'home_spa_night',
    title: 'Home spa night',
    section: DateIdeaSection.relax,
    about:
        'Turn your bathroom into a spa for the evening. It is cheap, easy and it feels indulgent.',
    activities: [
      'Make a face mask from kitchen items',
      'Light candles and play soft music',
      'Soak your feet in warm water',
      'Drink herbal tea',
    ],
    tags: {
      DateIdeaTag.free,
      DateIdeaTag.atHome,
      DateIdeaTag.evening,
      DateIdeaTag.rainyDay,
    },
  ),
  DateIdea(
    key: 'foot_massage_swap',
    title: 'Foot massage swap',
    section: DateIdeaSection.relax,
    about:
        'Give each other a gentle foot or hand massage. Caring touch helps both of you unwind.',
    activities: [
      'Warm some oil or lotion',
      'Massage for ten minutes each',
      'Ask what feels good',
      'Finish with a warm drink',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'meditate_together',
    title: 'Meditate together',
    section: DateIdeaSection.relax,
    about:
        'Sit still and breathe side by side for a few minutes. Doing nothing together is better than it sounds.',
    activities: [
      'Pick a short guided session',
      'Sit comfortably facing each other',
      'Breathe slowly together',
      'Share how you feel afterwards',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome},
  ),
  DateIdea(
    key: 'nap_date',
    title: 'Nap date',
    section: DateIdeaSection.relax,
    about:
        'Plan an afternoon nap together. Good rest is underrated, and it is nicer shared.',
    activities: [
      'Close the curtains',
      'Put your phones on silent',
      'Set a thirty minute alarm',
      'Wake up with a cold drink',
    ],
    tags: {
      DateIdeaTag.free,
      DateIdeaTag.atHome,
      DateIdeaTag.daytime,
      DateIdeaTag.rainyDay,
    },
  ),
  DateIdea(
    key: 'lazy_sunday',
    title: 'Lazy Sunday',
    section: DateIdeaSection.relax,
    about:
        'Make no plans and go at your own pace all day. It lets you both slow down after a busy week.',
    activities: [
      'Sleep in',
      'Make a late breakfast',
      'Pick a film for the afternoon',
      'Stay in your comfy clothes',
    ],
    tags: {
      DateIdeaTag.free,
      DateIdeaTag.atHome,
      DateIdeaTag.daytime,
      DateIdeaTag.rainyDay,
    },
  ),
  DateIdea(
    key: 'hammock_afternoon',
    title: 'Hammock afternoon',
    section: DateIdeaSection.relax,
    about:
        'Hang a hammock or lay out a mat in the shade and rest. Gentle breeze, good company, nothing to do.',
    activities: [
      'Find a shady spot',
      'Bring a cold drink',
      'Listen to the leaves',
      'Talk about nothing in particular',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'tea_and_talk',
    title: 'Tea and talk',
    section: DateIdeaSection.relax,
    about:
        'Make a pot of tea and have a long, slow conversation. It is a simple way to really catch up.',
    activities: [
      'Brew something you both like',
      'Ask about the best part of your week',
      'Ask about the hardest part',
      'Listen without fixing',
    ],
    tags: {
      DateIdeaTag.free,
      DateIdeaTag.atHome,
      DateIdeaTag.evening,
      DateIdeaTag.rainyDay,
    },
  ),
  DateIdea(
    key: 'gratitude_evening',
    title: 'Gratitude evening',
    section: DateIdeaSection.relax,
    about:
        'Take turns saying what you are thankful for about each other and your life. It reminds you why you chose each other.',
    activities: [
      'Write three things each',
      'Read them out loud',
      'Add a few more',
      'Keep the notes in a jar',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'phone_free_evening',
    title: 'Phone-free evening',
    section: DateIdeaSection.relax,
    about:
        'Switch off your phones for the whole evening. Full attention from each other is rare, and it feels good.',
    activities: [
      'Put phones in another room',
      'Cook or play a game',
      'Light a candle',
      'Notice how different it feels',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'pool_day',
    title: 'Pool day',
    section: DateIdeaSection.relax,
    about:
        'Spend an afternoon lounging by a pool. Cool water and no plans make for an easy day.',
    activities: [
      'Bring a book and sunscreen',
      'Float together for a while',
      'Share a cold snack',
      'Race a lap for fun',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'stretch_and_breathe',
    title: 'Stretch and breathe',
    section: DateIdeaSection.relax,
    about:
        'Do a gentle stretching routine and slow your breathing. Your body will thank you both.',
    activities: [
      'Follow a short video',
      'Stretch side by side',
      'Count breaths together',
      'Finish with a glass of water',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.atHome, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'sit_by_the_water',
    title: 'Sit by the water',
    section: DateIdeaSection.relax,
    about:
        'Find a quiet spot near a lake, river or the sea and just sit. Water is soothing, and silence feels easy there.',
    activities: [
      'Bring a blanket and some fruit',
      'Watch the water',
      'Talk or stay quiet',
      'Stay until the light changes',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'night_drive',
    title: 'Night drive',
    section: DateIdeaSection.adventure,
    about:
        'Drive with the windows down and music on and no plan. Quiet roads at night feel like a secret.',
    activities: [
      'Pick a playlist you both love',
      'Choose a safe, quiet route',
      'Stop for a snack on the way',
      'Park somewhere with a view',
    ],
    tags: {DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'explore_a_new_town',
    title: 'Explore a new town',
    section: DateIdeaSection.adventure,
    about:
        'Visit a town or neighbourhood you have never been to. Finding it together makes it your own.',
    activities: [
      'Pick a place within an hour or two',
      'Wander without a map for a while',
      'Eat at a local spot',
      'Find one thing to bring home',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'weekend_getaway',
    title: 'Weekend getaway',
    section: DateIdeaSection.adventure,
    about:
        'Leave town for a night or two and see somewhere new. A change of scene lets you both really switch off.',
    activities: [
      'Choose a place that suits your budget',
      'Plan one thing and leave the rest open',
      'Eat a meal you will remember',
      'Take plenty of photos',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'hot_air_balloon',
    title: 'Hot air balloon',
    section: DateIdeaSection.adventure,
    about:
        'Float above the countryside at sunrise. It is a bucket list moment you share.',
    activities: [
      'Book a flight on a clear day',
      'Dress warmly',
      'Hold hands as you rise',
      'Have breakfast after landing',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'road_trip',
    title: 'Road trip',
    section: DateIdeaSection.adventure,
    about: 'Pick a direction, fill the tank and go. The journey is the point.',
    activities: [
      'Make a playlist together',
      'Pack snacks and water',
      'Stop at anything interesting',
      'Take turns driving and navigating',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'tourist_in_your_city',
    title: 'Tourist in your city',
    section: DateIdeaSection.adventure,
    about:
        'Spend a day visiting the places visitors go to, in your own town. You will find things you have never noticed.',
    activities: [
      'Look up the top sights',
      'Take a photo at each',
      'Eat like a tourist',
      'Rate your own city out of ten',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'amusement_park',
    title: 'Amusement park',
    section: DateIdeaSection.adventure,
    about:
        'Ride the rides and eat the snacks like kids. Screaming together brings you closer than you would think.',
    activities: [
      'Pick your must-do rides',
      'Hold hands on the scary one',
      'Share something sweet',
      'Win a prize at a stall',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'boat_ride',
    title: 'Boat ride',
    section: DateIdeaSection.adventure,
    about:
        'Take a boat across a lake, river or the sea. Being on the water changes how everything looks.',
    activities: [
      'Pick a short trip',
      'Bring a light jacket',
      'Watch the shore drift by',
      'Share a snack on deck',
    ],
    tags: {DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'camping',
    title: 'Camping',
    section: DateIdeaSection.adventure,
    about:
        'Spend a night under canvas or the stars. You will cook, chat and sleep far from the noise.',
    activities: [
      'Pick a safe, quiet site',
      'Pack food you can cook easily',
      'Build a fire if it is allowed',
      'Wake up early to see the sunrise',
    ],
    tags: {DateIdeaTag.daytime, DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'volunteer_together',
    title: 'Volunteer together',
    section: DateIdeaSection.adventure,
    about:
        'Give an afternoon to a cause you both care about. Helping others as a pair feels good and shows what you value.',
    activities: [
      'Choose a cause you share',
      'Sign up for a short shift',
      'Talk about how it felt',
      'Plan to do it again',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'market_wander',
    title: 'Market wander',
    section: DateIdeaSection.adventure,
    about:
        'Stroll through a busy market with no list. Colour, noise and small treasures are everywhere.',
    activities: [
      'Set a small budget each',
      'Find something for each other',
      'Try a snack from a stall',
      'Bargain together',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'random_bus_ride',
    title: 'Random bus ride',
    section: DateIdeaSection.adventure,
    about:
        'Hop on a bus or trotro, ride to the end of the line and see what is there. It costs almost nothing.',
    activities: [
      'Pick a route you have never taken',
      'Get off at a stop that looks interesting',
      'Find somewhere to eat',
      'Find your way home together',
    ],
    tags: {DateIdeaTag.free, DateIdeaTag.daytime},
  ),
  DateIdea(
    key: 'mystery_date',
    title: 'Mystery date',
    section: DateIdeaSection.adventure,
    about:
        'One of you plans the whole day and keeps it secret. Trusting each other with the surprise is half the fun.',
    activities: [
      'Pick who plans',
      'Give only the time to meet',
      'Dress for anything',
      'Swap roles next time',
    ],
    tags: {DateIdeaTag.evening},
  ),
  DateIdea(
    key: 'waterfall_trip',
    title: 'Waterfall trip',
    section: DateIdeaSection.adventure,
    about:
        'Walk to a waterfall and cool off in the mist. The sound and the green around you refresh you both.',
    activities: [
      'Pick a safe, well-known trail',
      'Bring water and a snack',
      'Take photos in the spray',
      'Rest and enjoy the sound',
    ],
    tags: {DateIdeaTag.daytime},
  ),
];
