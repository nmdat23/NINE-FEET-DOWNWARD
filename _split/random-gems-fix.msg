test(breakables): fix the freed block check in the random gem test

The block is already freed after three frames, so is_queued_for_deletion()
failed on it. Check is_instance_valid first.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
