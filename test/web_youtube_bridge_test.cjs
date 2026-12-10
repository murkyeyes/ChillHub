const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const source = fs.readFileSync(path.join(__dirname, '../web/youtube_player.html'), 'utf8').match(/<script>([\s\S]*?)<\/script>/)[1];

function setup(video = 'R6MlUcmOul8', search = '') {
  const events = {}, documentEvents = {}, messages = [];
  let options, state = 5, pauses = 0, plays = 0, seek, volume;
  const parent = { postMessage: (data, origin) => messages.push({ ...JSON.parse(data), origin }) };
  const api = { getPlayerState: () => state, pauseVideo: () => { pauses++; }, playVideo:()=>{plays++;}, getCurrentTime:()=>12, getDuration:()=>180, seekTo:value=>{seek=value;}, setVolume:value=>{volume=value;} };
  const document = { documentElement:{dataset:{}}, hidden: false, createElement: () => ({}), head: { append() {} }, addEventListener: (name, handler) => documentEvents[name] = handler };
  const context = { URLSearchParams, location: { hash: '#' + video, origin: 'http://127.0.0.1:8080', search }, parent, document, YT: { Player: function(id, config) { options = config; return api; } } };
  context.window = { addEventListener: (name, handler) => events[name] = handler, setInterval(){} };
  vm.runInNewContext(source, context);
  context.window.onYouTubeIframeAPIReady();
  return {
    messages, parent, document, documentEvents,
    get options() { return options; }, get pauses() { return pauses; },
    get plays(){return plays;},get seek(){return seek;},get volume(){return volume;},
    ready: () => options.events.onReady(),
    error: (code) => options.events.onError({ data: code }),
    state: (value) => { state = value; options.events.onStateChange({ data: value }); },
    pause: (override = {}) => events.message({ origin: context.location.origin, source: parent, data: JSON.stringify({ channel: 'chillhub-youtube', videoId: video, type: 'pause' }), ...override }),
    command:(type,extra={},override={})=>events.message({origin:context.location.origin,source:parent,data:JSON.stringify({channel:'chillhub-youtube',videoId:video,type,...extra}),...override}),
  };
}

test('embeds the actual ID with an explicit origin and no autoplay', () => {
  const env = setup();
  assert.equal(env.options.videoId, 'R6MlUcmOul8');
  assert.equal(env.options.playerVars.origin, 'http://127.0.0.1:8080');
  assert.equal(env.options.playerVars.autoplay, 0);
  assert.equal(env.options.playerVars.controls, 1);
});
test('rejects commands from a different origin or window', () => {
  const env = setup(); env.ready(); env.state(1);
  env.pause({ origin: 'https://other.example' });
  env.pause({ source: {} });
  assert.equal(env.pauses, 0);
});
test('acknowledges pause only after playback actually pauses', () => {
  const env = setup(); env.ready(); env.state(1); env.pause();
  assert.equal(env.pauses, 1);
  assert.equal(env.messages.filter(m => m.type === 'paused').length, 0);
  env.state(2);
  assert.equal(env.messages.filter(m => m.type === 'paused').length, 1);
});
test('already paused player acknowledges without starting playback', () => {
  const env = setup(); env.ready(); env.pause();
  assert.equal(env.pauses, 0);
  assert.equal(env.messages.at(-1).type, 'paused');
});
test('hidden document pauses but visible document does not interrupt focus', () => {
  const env = setup(); env.ready();
  env.documentEvents.visibilitychange(); assert.equal(env.pauses, 0);
  env.document.hidden = true;
  env.documentEvents.visibilitychange(); assert.equal(env.pauses, 1);
});
test('invalid video IDs are rejected before creating the external player', () => {
  const env = setup('bad<id>');
  assert.equal(env.options, undefined);
  assert.equal(env.messages.at(-1).type, 'error');
  assert.equal(env.messages.at(-1).code, 2);
});
test('queue playback enables autoplay only for explicit opt-in', () => {
  assert.equal(setup('R6MlUcmOul8','?autoplay=1').options.playerVars.autoplay,1);
  assert.equal(setup('R6MlUcmOul8','?autoplay=true').options.playerVars.autoplay,0);
});
test('ended event forwards the current video identity to the queue', () => {
  const env=setup();env.ready();env.state(0);
  assert.equal(env.messages.at(-1).videoId,'R6MlUcmOul8');
  assert.equal(env.messages.at(-1).type,'state');
  assert.equal(env.messages.at(-1).state,0);
});
test('radio starts without auto-playing and switches back to video on demand',()=>{
  const env=setup('R6MlUcmOul8','?radio=1');
  assert.equal(env.document.documentElement.dataset.mode,'radio');assert.equal(env.plays,0);
  env.command('mode',{mode:'video'});assert.equal(env.document.documentElement.dataset.mode,'video');
});
test('radio transport only acts after ready and clamps seek and volume',()=>{
  const env=setup();env.command('play');assert.equal(env.plays,0);env.ready();
  env.command('play');assert.equal(env.plays,1);
  env.command('seek',{value:999});assert.equal(env.seek,180);
  env.command('volume',{value:-5});assert.equal(env.volume,0);
  env.command('volume',{value:200});assert.equal(env.volume,100);
  env.command('seek',{value:'unsafe'});assert.equal(env.seek,180);
});
test('radio controls reject foreign-origin commands',()=>{
  const env=setup();env.ready();env.command('play',{}, {origin:'https://other.example'});assert.equal(env.plays,0);
  env.command('mode',{mode:'radio'},{source:{}});assert.equal(env.document.documentElement.dataset.mode,'video');
});

test('embedding errors are terminal for playback but keep pause and mode usable',()=>{
  for (const code of [101,150,100,153,5]) {
    const env=setup();env.ready();env.error(code);
    assert.equal(env.messages.at(-1).type,'error');
    assert.equal(env.messages.at(-1).code,code);
    env.command('play');env.command('seek',{value:20});env.command('volume',{value:50});
    assert.equal(env.plays,0);assert.equal(env.seek,undefined);assert.equal(env.volume,undefined);
    env.command('mode',{mode:'video'});assert.equal(env.document.documentElement.dataset.mode,'video');
    env.pause();assert.equal(env.messages.at(-1).type,'paused');
  }
});
