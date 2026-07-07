#!/bin/bash
git switch -c "$1"
git push -u origin "$1"
