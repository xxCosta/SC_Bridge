#!/bin/bash

echo '
set -g prefix C-Space
unbind C-b
bind C-Space send-prefix' >> ~/.tmux.conf

tmux new -d -s ngrok 'ngrok start --all' 
bun run dev

