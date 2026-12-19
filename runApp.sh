#!/bin/bash
set -e

echo "App started"
./setup.sh

git clone https://github.com/20cs085/Enterprise-Bot.git


chmod -R 777 Enterprise-Bot

cd Enterprise-Bot

./runApp.sh

