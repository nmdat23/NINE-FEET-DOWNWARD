fix(breakables): let chained blocks drop their gems

A block broken by Chain break dies from a timer, and its queue_free()
ran before the deferred GemDropper call, so it dropped nothing. Such a
block now frees itself deferred, after the drop.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
