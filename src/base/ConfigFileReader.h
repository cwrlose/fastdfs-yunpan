/*
 * ConfigFileReader.h
 *
 *  Created on: 2013-7-2
 *      Author: ziteng@mogujie.com
 */

#ifndef CONFIGFILEREADER_H_
#define CONFIGFILEREADER_H_

#include "util.h"

class CConfigFileReader
{
public:
    CConfigFileReader(const char *filename);
    ~CConfigFileReader();

    /// @brief 获取配置变量的值
    /// @param name 配置变量
    /// @return NULL if the variable is empty or doesn't exist
    char *GetConfigName(const char *name);
    int SetConfigValue(const char *name, const char *value);

private:
    void _LoadFile(const char *filename);
    int _WriteFIle(const char *filename = NULL);
    void _ParseLine(char *line);
    char *_TrimSpace(char *name);

    bool m_load_ok;
    map<string, string> m_config_map;
    string m_config_file;
};

#endif /* CONFIGFILEREADER_H_ */
