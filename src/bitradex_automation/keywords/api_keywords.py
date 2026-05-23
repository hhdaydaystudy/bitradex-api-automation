#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
API测试关键字库
提供环境配置管理和通用API测试方法
"""

import os
import yaml
import json
import urllib3
from robot.api.deco import keyword
from robot.libraries.BuiltIn import BuiltIn
from RequestsLibrary import RequestsLibrary
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry


class ApiKeywords:
    """API测试关键字库"""
    
    def __init__(self):
        self.builtin = BuiltIn()
        self.requests = RequestsLibrary()
        self.current_env = None
        self.config = None
        self._load_config()
    
    def _load_config(self):
        """加载配置文件"""
        config_path = os.path.join(os.path.dirname(__file__), '..', 'config', 'environments.yaml')
        try:
            with open(config_path, 'r', encoding='utf-8') as f:
                self.config = yaml.safe_load(f)
        except Exception as e:
            raise Exception(f"加载配置文件失败: {e}")
    
    @keyword("设置测试环境")
    def set_environment(self, env_name=None):
        """
        设置测试环境
        
        Args:
            env_name: 环境名称 (test/prod/bitradex_test)，如果不指定则使用默认环境或ENV变量
        """
        if env_name is None:
            # 尝试从Robot Framework变量中获取ENV
            try:
                env_name = self.builtin.get_variable_value("${ENV}")
            except:
                pass
            
            if env_name is None:
                env_name = self.config.get('default_env', 'test')
        
        if env_name not in self.config['environments']:
            raise ValueError(f"不支持的环境: {env_name}，支持的环境: {list(self.config['environments'].keys())}")
        
        self.current_env = env_name
        env_config = self.config['environments'][env_name]
        
        # 设置全局变量
        self.builtin.set_global_variable("${BASE_URL}", env_config['base_url'])
        self.builtin.set_global_variable("${TIMEOUT}", env_config['timeout'])
        self.builtin.set_global_variable("${ENV_NAME}", env_config['name'])
        
        # 禁用SSL警告
        urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
        
        # 创建会话
        self.requests.create_session(
            alias='api_session',
            url=env_config['base_url'],
            headers=env_config.get('headers', {}),
            timeout=env_config['timeout'],
            verify=False  # 禁用SSL验证以避免警告
        )
        
        self.builtin.log(f"已切换到环境: {env_config['name']} ({env_config['base_url']})")
        return env_config
    
    @keyword("发送GET请求")
    def send_get_request(self, endpoint, params=None, headers=None, expected_status=200):
        """
        发送GET请求
        
        Args:
            endpoint: 接口路径
            params: 查询参数
            headers: 请求头
            expected_status: 期望的状态码
        
        Returns:
            响应对象
        """
        if self.current_env is None:
            self.set_environment()
        
        response = self.requests.get_on_session(
            alias='api_session',
            url=endpoint,
            params=params,
            headers=headers
        )
        
        # 验证状态码
        if response.status_code != expected_status:
            raise AssertionError(
                f"状态码不匹配: 期望 {expected_status}, 实际 {response.status_code}"
            )
        
        self.builtin.log(f"GET {endpoint} - 状态码: {response.status_code}")
        return response
    
    @keyword("发送POST请求")
    def send_post_request(self, endpoint, data=None, json_data=None, headers=None, expected_status=200):
        """
        发送POST请求
        
        Args:
            endpoint: 接口路径
            data: 表单数据
            json_data: JSON数据
            headers: 请求头
            expected_status: 期望的状态码
        
        Returns:
            响应对象
        """
        if self.current_env is None:
            self.set_environment()
        
        response = self.requests.post_on_session(
            alias='api_session',
            url=endpoint,
            data=data,
            json=json_data,
            headers=headers
        )
        
        # 验证状态码
        if response.status_code != expected_status:
            raise AssertionError(
                f"状态码不匹配: 期望 {expected_status}, 实际 {response.status_code}"
            )
        
        self.builtin.log(f"POST {endpoint} - 状态码: {response.status_code}")
        return response
    
    @keyword("发送PUT请求")
    def send_put_request(self, endpoint, data=None, json_data=None, headers=None, expected_status=200):
        """发送PUT请求"""
        if self.current_env is None:
            self.set_environment()
        
        response = self.requests.put_on_session(
            alias='api_session',
            url=endpoint,
            data=data,
            json=json_data,
            headers=headers
        )
        
        if response.status_code != expected_status:
            raise AssertionError(
                f"状态码不匹配: 期望 {expected_status}, 实际 {response.status_code}"
            )
        
        self.builtin.log(f"PUT {endpoint} - 状态码: {response.status_code}")
        return response
    
    @keyword("发送DELETE请求")
    def send_delete_request(self, endpoint, headers=None, expected_status=200):
        """发送DELETE请求"""
        if self.current_env is None:
            self.set_environment()
        
        response = self.requests.delete_on_session(
            alias='api_session',
            url=endpoint,
            headers=headers
        )
        
        if response.status_code != expected_status:
            raise AssertionError(
                f"状态码不匹配: 期望 {expected_status}, 实际 {response.status_code}"
            )
        
        self.builtin.log(f"DELETE {endpoint} - 状态码: {response.status_code}")
        return response
    
    @keyword("验证响应JSON字段")
    def verify_json_field(self, response, field_path, expected_value):
        """
        验证响应JSON中的字段值
        
        Args:
            response: 响应对象
            field_path: 字段路径，如 'data.user.name'
            expected_value: 期望值
        """
        try:
            json_data = response.json()
        except Exception:
            raise AssertionError("响应不是有效的JSON格式")
        
        # 解析字段路径
        fields = field_path.split('.')
        current_data = json_data
        
        for field in fields:
            if isinstance(current_data, dict) and field in current_data:
                current_data = current_data[field]
            else:
                raise AssertionError(f"字段路径 '{field_path}' 不存在")
        
        if current_data != expected_value:
            raise AssertionError(
                f"字段值不匹配: 路径 '{field_path}', 期望 '{expected_value}', 实际 '{current_data}'"
            )
        
        self.builtin.log(f"字段验证成功: {field_path} = {expected_value}")
    
    @keyword("获取响应JSON字段值")
    def get_json_field_value(self, response, field_path):
        """
        获取响应JSON中的字段值
        
        Args:
            response: 响应对象
            field_path: 字段路径
        
        Returns:
            字段值
        """
        try:
            json_data = response.json()
        except Exception:
            raise AssertionError("响应不是有效的JSON格式")
        
        fields = field_path.split('.')
        current_data = json_data
        
        for field in fields:
            if isinstance(current_data, dict) and field in current_data:
                current_data = current_data[field]
            else:
                raise AssertionError(f"字段路径 '{field_path}' 不存在")
        
        self.builtin.log(f"获取字段值: {field_path} = {current_data}")
        return current_data
    
    @keyword("打印响应内容")
    def print_response(self, response):
        """打印响应内容用于调试"""
        self.builtin.log(f"状态码: {response.status_code}")
        self.builtin.log(f"响应头: {dict(response.headers)}")
        try:
            json_data = response.json()
            self.builtin.log(f"响应体: {json.dumps(json_data, ensure_ascii=False, indent=2)}")
        except:
            self.builtin.log(f"响应体: {response.text}")