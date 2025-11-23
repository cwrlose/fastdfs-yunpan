#!/bin/bash

WORKSPACE='/home/fastdfs'
PROJECT='graph-bed-share-cloud'

apt install -y cmake
apt install -y mysql-server
apt install -y libmysqlclient-dev

# Install and compile hiredis
if [ ! -e ${WORKSPACE}/hiredis ];then
	echo "error: hiredis doesn't exist."
	cd $WORKSPACE
	git clone https://github.com/redis/hiredis.git
fi
if [ ! -e '/usr/local/include/hiredis' ];then
	mkdir ${WORKSPACE}/hiredis/build
	cd ${WORKSPACE}/hiredis/build || exit
	cmake ..
	make && make install
fi

# Run MySQL and create a database 'graph-bed'
service mysql start
mysql -uroot < ${WORKSPACE}/${PROJECT}/meta/graph-bed.sql
# Run redis
redis-server /etc/redis/redis.conf

# Compile my project
if [ ! -e ${WORKSPACE}/${PROJECT} ];then
	echo "error: ${WORKSPACE}/${PROJECT} doesn't exist. Line:$LINENO"
	exit 1
fi
mkdir ${WORKSPACE}/${PROJECT}/build
cd ${WORKSPACE}/${PROJECT}/build || exit
cmake ../src/
make
if [ ! -e ${WORKSPACE}/${PROJECT}/build/tc_http_server.conf ];then
	cd ${WORKSPACE}/${PROJECT}/build
	cp ../src/tc_http_server.conf .
fi


