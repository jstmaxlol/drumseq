# drumseq
a simple drum sequencer for your terminal!

## usage
usage: `drumseq [options] [pattern]`

#### options:
*  `-x` : loop pattern indefinitely
*  `-bpm=VAL` : set tempo in BPM (default 120)
*  `-v` : verbose mode (print info)
*  `-d DIR` : use drum kit from DIR instead of generating sounds

#### pattern elements:
* `k`   : kick
* `s`   : snare
* `ch`  : closed hi-hat
* `h`   : open hi-hat

#### notes:
  press `q` at any time to quit

#### split sequence example:
  `drumseq -x -v -bpm=120 k k s - k k k s`
  * => `plays 'k k s' once, then loops 'k k k s' indefinitely`
