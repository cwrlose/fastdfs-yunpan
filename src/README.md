
# 概要介绍

编译说明
mkdir build
cd build
cmake ..
make
得到执行文件
tc_http_server


需要将修改的tc_http_server.conf的拷贝到执行目录。

目前该版本为单线程版本，日志也直接打印到控制台，随着课程会不断迭代。

# HttpConn

## 发送数据

接口：CHttpConn::Send(...)

```plantuml 
@startuml

start
:发送数据;

switch (发送数据?)
case (发送成功)
  :成功;
case (未完全发送成功)
  :把剩余未发送的数据接入__"发送缓冲区"__，等待被发送;
case (失败)
  :报错;
endswitch

stop

@enduml

```

## 接收连接

接口：CHttpConn::OnConnect(...)


## 接收数据

接口：CHttpConn::OnRead()

工作流程：
1.  每次请求对应一个HTTP连接，所以读完数据后，不用在同一个连接里面准备读取下个请求
2. 如果buf_len 过长可能是受到攻击，则断开连接，正常的url最大长度为2048，我们接受的所有数据长度不得大于2K
3. 解析数据
4. 调用Api，例如 /api/reg /api/login



## 状态

|状态|情形|
|---|---|
|CONN_STATE_IDLE||
|CONN_STATE_CONNECTED|连接成功 OnConnect(...)|
|CONN_STATE_OPEN||
|CONN_STATE_CLOSED|关闭连接 Close()|




# netlib





# MySQL连接池

## UML

CDBConn类：

- 有两个私有成员变量：row_num和m_pDBPool。
- 有一个公共方法ExecuteQuery()用于执行查询。
- 有一系列其他公共方法，如Execute...()、StartTransaction()、Commit()和Rollback()。
- 与CDBPool之间有多对一的关系，表示CDBConn包含在CDBPool中。

CDBPool类：

- 有一系列私有成员变量，如m_pool_name、m_db_server_ip等。
- 有一个私有成员变量m_free_list和一个私有成员变量m_used_list，分别用于跟踪空闲和正在使用的数据库连接。
- 使用了互斥锁和条件变量来实现多线程访问控制。
- 有一系列公共方法，如Init()、GetDBConn()、RelDBConn()、GetPoolName()等。
- 与CDBConn之间有多对一的关系，表示CDBPool包含多个CDBConn。
- 与CDBManager之间也有多对一的关系，表示CDBPool包含在CDBManager中。

CDBManager类：

- 有一个静态成员变量s_db_manager，表示CDBManager的唯一实例。
- 有一个私有成员变量m_dbpool_map，是一个映射，用于存储不同数据库连接池的引用。
- 构造函数私有化，表示该类使用单例模式。
- 有一系列公共方法，如getInstance()、Init()、GetDBConn()、RelDBConn()等。
- 与CDBPool之间有多对一的关系，表示CDBManager包含多个CDBPool。

![](https://cdn.nlark.com/yuque/__puml/2fd665bdb621dd8ea25d38e8df66c008.svg#lake_card_v2=eyJ0eXBlIjoicHVtbCIsImNvZGUiOiJAc3RhcnR1bWxcblxuY2xhc3MgQ0RCQ29ubiB7XG4gIC1yb3dfbnVtXG4gIC1tX3BEQlBvb2xcblx0LW1fbXlzcWxcbiAgK0V4ZWN1dGVRdWVyeSgpXG5cdCtFeGVjdXRlLi4uKClcblx0K1N0YXJ0VHJhbnNhY3Rpb24oKSBib29sXG5cdCtDb21taXQoKSBib29sXG5cdCtSb2xsYmFjaygpIGJvb2xcbn1cblxuY2xhc3MgQ0RCUG9vbCB7XG5cdC1tX3Bvb2xfbmFtZSBzdHJpbmdcblx0LW1fZGJfc2VydmVyX2lwIHN0cmluZ1xuXHQtLi4uXG5cdC1tX2ZyZWVfbGlzdCBcdGxpc3Q8Q0RCQ29ubiAqPlxuXHQtbV91c2VkX2xpc3QgXHRsaXN0PENEQkNvbm4gKj5cblx0LW1fbXV0ZXggXHRcdFx0c3RkOjptdXRleFxuXHQtbV9jb25kX3ZhciBcdHN0ZDo6Y29uZGl0aW9uX3ZhcmlhYmxlXG5cdC1tX2Fib3J0X3JlcXVlc3RcdGJvb2xcblx0K0luaXQoKSBpbnRcblx0K0dldERCQ29ubihjb25zdCBpbnQgdGltZW91dF9tcyA9IDApIENEQkNvbm4gKlxuXHQrUmVsREJDb25uKENEQkNvbm4gKnBDb25uKSB2b2lkIFxuXHQrR2V0UG9vbE5hbWUoKSBjb25zdCBjaGFyICpcblx0K0dldC4uLigpIGNvbnN0IGNoYXIgKlxufVxuXG5jbGFzcyBDREJNYW5hZ2VyIHtcblx0LXtzdGF0aWN9IHNfZGJfbWFuYWdlciA6IENEQk1hbmFnZXIgKlxuXHQtbV9kYnBvb2xfbWFwIDogbWFwPHN0cmluZywgQ0RCUG9vbCAqPlxuXHQtQ0RCTWFuYWdlcigpXG5cdCt7YWJzdHJhY3R9IH5DREJNYW5hZ2VyKClcblx0K3tzdGF0aWN9IGdldEluc3RhbmNlKCkgOiBDREJNYW5hZ2VyICpcblx0K0luaXQoKSA6IGludCBcblx0K0dldERCQ29ubihkYnBvb2xfbmFtZSA6IGNvbnN0IGNoYXIgKikgOiBDREJDb25uICpcblx0K1JlbERCQ29ubihwQ29ubiA6IENEQkNvbm4gKikgOiB2b2lkIFxufVxuXG5DREJDb25uIFwibWFueVwiICotLSBcIjFcIiBDREJQb29sIDog5YyF5ZCrXG5DREJQb29sIFwibWFueVwiICotLSBcIjFcIiBDREJNYW5hZ2VyIDog5YyF5ZCrXG5cbm5vdGUgcmlnaHQgb2YgQ0RCQ29ubjo6RXhlY3V0ZS4uLlxuICDnnIHnlaXlpJrkuKpzcWzmiafooYzmlrnms5VcbmVuZCBub3RlXG5cbm5vdGUgcmlnaHQgb2YgQ0RCTWFuYWdlcjo6SW5pdFxuICDmoLnmja7phY3nva7mlofku7YuY29uZiDlhbPplK7lrZfliJ3lp4vljJZcbmVuZCBub3RlXG5cbkBlbmR1bWwiLCJ1cmwiOiJodHRwczovL2Nkbi5ubGFyay5jb20veXVxdWUvX19wdW1sLzJmZDY2NWJkYjYyMWRkOGVhMjVkMzhlOGRmNjZjMDA4LnN2ZyIsImlkIjoicjBSTnIiLCJtYXJnaW4iOnsidG9wIjp0cnVlLCJib3R0b20iOnRydWV9LCJjYXJkIjoiZGlhZ3JhbSJ9)

## Support The Following Parameters

DBInstances：单例名称，参数个数：1个或多个

|参数|描述|
|---|---|
|*_host			|服务器ip|
|*_port			|端口|
|*_dbname		|数据库名称|
|*_username		|用户名|
|*_password		|密码|
|*_maxconncnt	|连接池连接数|

示例如下：
```bash
#configure for mysql
DBInstances=tuchuang_master,tuchuang_slave
#tuchuang_master
tuchuang_master_host=127.0.0.1
tuchuang_master_port=3306
tuchuang_master_dbname=0voice_tuchuang
tuchuang_master_username=root
tuchuang_master_password=123456
tuchuang_master_maxconncnt=4
```



# 配置文件


## 项目支持的变量

|变量	|描述	|
|---	|---	|
|HttpListenIP|监听IP|
|HttpPort|监听port|
|web_server_ip||
|web_server_port||
|---fast-dfs---|------	|
|dfs_path_client|dfs客户端配置文件|
|storage_web_server_ip|storage服务器ip|
|storage_web_server_port|storage服务器port|







## 类设计与分析

配置文件解析定义：
```c++
class CConfigFileReader
{
public:
    CConfigFileReader(const char *filename);
    ~CConfigFileReader();

    char *GetConfigName(const char *name);
    int   SetConfigValue(const char *name, const char *value);

private:
    void  _LoadFile(const char *filename);
    int   _WriteFIle(const char *filename = NULL);
    void  _ParseLine(char *line);
    char *_TrimSpace(char *name);

    bool m_load_ok;
    std::map<std::string, std::string> m_config_map;
    std::string m_config_file;
};

```