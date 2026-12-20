// IDs must never be reassigned. Only worldwide cleared recordings may
// enter this catalogue. Keep the matching 60-second file in api/music.
function recording(
  id: number,
  title: string,
  isrc: string,
  waveform: string,
  lrc = '',
) {
  return {
    id,
    title,
    artist: 'Kevin MacLeod',
    waveform,
    lrc,
    lyrics: Boolean(lrc),
    credit: `Kevin MacLeod · https://incompetech.com/music/royalty-free/?isrc=${isrc}\nCC BY 4.0 · https://creativecommons.org/licenses/by/4.0/\nMono excerpt · interactive scratching`,
  };
}

function duru(id: number, title: string, file: string, waveform: string) {
  const source = `https://github.com/uncle-sheepsky/duru-ai-cc0-bgm/blob/21f08fd3e3e63454e6993666ae48a45ab7db60cc/mp3/${file}.mp3`;
  return {
    id,
    title,
    artist: 'DURU-AI',
    waveform,
    lyrics: false,
    lrc: '',
    credit: `DURU-AI · ${source}\nCC0 1.0 · https://creativecommons.org/publicdomain/zero/1.0/\nMono excerpt · interactive scratching`,
  };
}

export const recordings = [
  recording(
    100,
    'Carefree',
    'USUAN1400037',
    'bdcbcba9acdddbdb9aaabedebaa9adcdcbbccbcbaaceecbea99babfecba8babddbddcafecdccabcca87fcfabcd9abab9cbec',
  ),
  recording(
    101,
    'Monkeys Spinning Monkeys',
    'USUAN1400011',
    '898aa889cbda9ab8a9987b49998988899666797735498778a99acbcf899a89999a786988999898678a873556878766777655',
  ),
  recording(
    102,
    'Fluffing a Duck',
    'USUAN1100768',
    'ac8b9cdccbba8ac9c9cdadab899baa46b9d9a9889c97ddaefc3187ba7bbda9db997aaaa9baada797a6a3babbbb997b8a9aba',
  ),
  recording(
    103,
    'Sneaky Snitch',
    'USUAN1100772',
    'd564a5568e76486878c8655b568ca56e26aa7c59483975f68487668e59495598e696a19d9755c4d694aefdccdcabc6937545',
  ),
  recording(
    105,
    'Local Forecast - Elevator',
    'USUAN1300012',
    '367a766655787667786533222322344334333345885444459676543448668645442767855344bfb88a9767657a8668896645',
  ),
  recording(
    106,
    'Investigations',
    'USUAN1100646',
    'c877f8a588918885ab856d887b8b478c4553457346c326c536553556358a225c33335a335b2379538665658236a458c347c7',
  ),
  recording(
    108,
    'The Builder',
    'USUAN1400016',
    '1111112222225988a99a89887b999b9f988aea9b7b9889998877893c95a322165989a7ba999aacedaa9ab9bc98aa9aa7ba98',
  ),
  recording(
    109,
    'Pixelland',
    'USUAN1500076',
    'ebbdbbcdbacbeacbbdbbfabbbadbccdbcdebcdbbfbbcdbbfecccbddbccdcecdccdbfccccecdcdccdedbcaacdbbdaadbbbbaa',
  ),
  recording(
    110,
    'Wallpaper',
    'USUAN1100843',
    'beb7b9acdbc9aa9cbbdd7ca8dcaeb99cbbbcd8c98bccfb7a89adbeaba8cabdebd9bc7cdb9b9bbcdc9bbbdbdeb7c9acecea9b',
  ),
  recording(
    111,
    'Life of Riley',
    'USUAN1400054',
    '95a5b6b8978899bc79799cbb796a8cee9c9b6b8b8b896aab8a7a7aafab6aabb88797a99797a8abb796a8cba696b9ecc67685',
  ),
  recording(
    112,
    'Jaunty Gumption',
    'USUAN1300017',
    '6656b7443547676b9444445666b7665654666b9566677557758467586866586f976565b7766566566b85666655556a666554',
  ),
  recording(
    113,
    'Hyperfun',
    'USUAN1400038',
    'a8999aaabdbabcbcdb9adeecdccdcd89ffdccbcdccdcab978babcacdbbcaaca9ccdcdc98edddbba8bbeaefedbbaacbbcabeb',
  ),
  recording(
    114,
    'Merry Go',
    'USUAN1100731',
    '8977b968776789778a78886bdabcba9bacfeb8a6675995e7a978657668cba776877958ce897598775889a776877986a88b8a',
  ),
  duru(
    115,
    'Music from Code',
    'duru-ai-ep2-music',
    '666645555666653555777766466877766647999888887a9a8788899baa9899abab99989ceecddddafeeebdcdccededbddcfc',
  ),
  duru(
    116,
    'Arcade Vibe',
    'duru-arcade-vibe',
    '83aacebbeeebcfbbeeebcebbc893bcbbeeebcebbdbdb9fb6fbdb8fb7ceebcebbee93332233324cbbeeebcecbeedbcfcbeeba',
  ),
  duru(
    117,
    'Channel Surf',
    'duru-rondo',
    '2224acdedceeddfdfeecffdddeeeecfdceeededcfdcdedceddeedefdeefdea494673939468394858ddddeddfddefddfeefc7',
  ),
  duru(
    118,
    'Lo-Fi Radio Room',
    'duru-roomscene-lofi',
    '33433342437d98d6ca5bb6c89a8ac7aa6bb8d79a99b4ca7bb8d7a85465522232f8bb6db6da9b7bd5bcaba8e8bd7baba98ea9',
  ),
  duru(
    119,
    'Rhythm Game',
    'hyak-ep1-rhythm',
    '112234568accbbaccbeeffeeefeeeefffeeeeeeeffeeeefeeefeeeefffeefeeeefffeefeeeeffeeefefeeffee99a9a9a9998',
  ),
  duru(
    120,
    'Suika',
    'hyak-ep3-suika',
    '112234568abbbaabbbeeeeedefeeeeeeeeefeeeeeeeeeeeeeeeeeeeeeeeeffeeeeeeeefeeeeeeefefeeeeeefe999999a9998',
  ),
  duru(
    121,
    'Black Hole',
    'hyak-ep4-blackhole',
    'a999999acbcceeccc8b8b8b8c8b8b8b8c8b8b8b8c8b8b8b8fbdbdbebfbdbebebfbdbdbebfbdbdbeba9a9a9a9a9a9a9a9cbcd',
  ),
  duru(
    122,
    '2048',
    'hyak-ep5-2048',
    '11234459bbbbbbbbbbbbccceeeeeeeeeeeeeeeeeeeeeeeeeeefeeeeffffefeefffffeeffffffeefefffe9a8a8a898a8a8a8b',
  ),
  duru(
    123,
    'Galaxy Collision',
    'hyak-ep6-galaxy',
    '44455679bbccccccdccddddaaa9a9aaa9a9a9a99aaaaaaa9a9aaadfefefefefeffeeeeefffefefeeefee877887877677877b',
  ),
  duru(
    124,
    'Bullet-Hell Dodge',
    'hyak-ep7-danmaku',
    '2222222adedeeeeedeeeeedcccccccddcccbcbcbdccdcccccccddeeedeefeffefeeeedfefefefeeefeed584838383838383e',
  ),
];
