# 目录介绍

## doc

## meta

|文件|描述|
|---|---|
|dockerfile-single|单机版环境|


# 数据库设计

mysql数据的元数据存储在 meta/graph_bed.sql


## 创建数据库

1. 删除数据库 grap_bed:`drop database grap_bed;`
2. 创建一个名称为 grap_bed 的数据库:`CREATE DATABASE grap_bed;`
3. 使用数据库 grap_bed:`use grap_bed;`



## 表设计

/* TODO: database relationship image */

share_picture_list 和 share_file_list 类似，只是 share_picture_list 只存储共享图片相关的信息，而
share_file_list 是存储共享文件（包括图片文件）相关的信息。

```sql
select user_name,password from user_info;
select user,count from user_file_count;
select user,md5,file_name,shared_status,pv from user_file_list;
select md5,file_id,url,size,count from file_info;
select user,md5,file_name,pv from share_file_list;
select user,filemd5,file_name,urlmd5,pv from share_picture_list;
```


### 用户信息表 (user_info)

|字段名 |含义| 类型 |是否允许空| 默认值 |其他|
|---|---|---|---|---|---|
|id |序号 |bigint| 否 | |自动递增，主键|
|user_name| 用户名称| varchar(32)| 否| | 唯一|
|nick_name |用户昵称 |varchar(32)| 否 | | |
|phone| 手机号码 |varchar(16)| 否 | | |
|email |邮箱 |varchar(64) |否 | | |
|password| 密码 |varchar(32)| 是| | 保存 md5 后的加密值|
|create_time| 用户创建时间 |TIMESTAMP |否 |CURRENT_TIMESTAMP| |

### 文件信息表 (file_info)

存储每个文件的完整信息

|字段名 |含义| 类型| 是否允许空| 默认值| 其他|
|---|---|---|---|---|---|
|id 		|序号 		|bigint 	|否 |null|自动递增，主键|
|md5 		|文件 md5 	|varchar(256) |否 |''||
|file_id 	|文件 id 	|varchar(256) |否 |'' |格式例如：/group1/M00/00/00/xxx.png|
|url 		|文件 url 	|varchar(512) |否 |'' |格式例如：192.168.1.2:80/group1/M00/00/00/xxx.png|
|size 		|文件大小 	|bigint 		|否 |0 |以字节为单位|
|type 		|文件类型 	|varchar(32) |是 |''| png, zip, mp4……|
|count 		|文件引用计数 |int| 否 |0| 默认为 1, 每增加一个用户拥有此文件，此计数器+1|

### 用户文件列表 (user_file_list)

用户拥有的文件


### 用户文件数量表 (user_file_count)

|字段名 |含义| 类型| 是否允许空| 默认值| 其他|
|---|---|---|---|---|---|
|id| 序号| int |否 | null |自动递增，主键|
|user |文件所属用户 |varchar(128)| 否| | xxx_share_xxx_file_xxx_list_xxx_count_xxx 表示共享用户|
|count| 拥有文件的数量|int| 否 |0| |


### 共享文件列表 (share_file_list)

|字段名 |含义| 类型| 是否允许空| 默认值| 其他|
|---|---|---|---|---|---|
|id 			|序号 			|int |否| |自动递增，主键|
|user 			|文件所属用户 	|varchar(32) |否|||
|md5 			|文件 md5 		|varchar(256) |否|||
|pv 			|访问量 			|int |否 ||默认值为 1，访问一次加 1|
|file_name 		|文件名字 		|varchar(128) |否|||
|create_time	|文件共享时间 	|timestamp |否| |CURRENT_TIMESTAMP|

### 共享图片列表 (share_picture_list)

|字段名 |含义| 类型| 是否允许空| 默认值| 其他|
|---|---|---|---|---|---|
|id 			|序号 			|int |否| |自动递增，主键|
|user 		|文件所属用户 	|varchar(32) |否|||
|filemd5 	|文件 md5 		|varchar(256) |否|||
|file_name 	|文件名字 		|varchar(128) |否|||
|urlmd5 		|图床 urlmd5 	|varchar(256) |否|||
|key 		|提取码 			|varchar(8) |否|||
|pv 			|访问量 			|int |否 ||默认值为 1，访问一次加 1|
|create_time |文件共享时间 	|timestamp |否| |CURRENT_TIMESTAMP|
