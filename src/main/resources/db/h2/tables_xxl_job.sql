-- Executor info table
CREATE TABLE xxl_job_group
(
    id           INT NOT NULL AUTO_INCREMENT,
    app_name     VARCHAR(64) NOT NULL COMMENT 'Executor AppName',
    title        VARCHAR(200) NOT NULL COMMENT 'Executor title',
    address_type TINYINT NOT NULL DEFAULT 0 COMMENT 'Executor address type: 0=auto-register, 1=manual entry',
    address_list TEXT COMMENT 'Executor address list, multiple addresses separated by commas',
    update_time  DATETIME DEFAULT NULL,
    PRIMARY KEY (id)
);

-- Executor registry table
CREATE TABLE xxl_job_registry
(
    id             INT NOT NULL AUTO_INCREMENT,
    registry_group VARCHAR(50)  NOT NULL,
    registry_key   VARCHAR(255) NOT NULL,
    registry_value VARCHAR(255) NOT NULL,
    update_time    DATETIME DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE INDEX i_g_k_v (registry_group, registry_key, registry_value)
);

-- Job info table
CREATE TABLE xxl_job_info
(
    id                        INT NOT NULL AUTO_INCREMENT,
    job_group                 INT NOT NULL COMMENT 'Executor primary key ID',
    job_desc                  VARCHAR(255) NOT NULL COMMENT 'Job description',
    add_time                  DATETIME DEFAULT NULL COMMENT 'Add time',
    update_time               DATETIME DEFAULT NULL COMMENT 'Update time',
    author                    VARCHAR(64) DEFAULT NULL COMMENT 'Author',
    alarm_email               VARCHAR(255) DEFAULT NULL COMMENT 'Alarm email',
    schedule_type             VARCHAR(50)  NOT NULL DEFAULT 'NONE' COMMENT 'Schedule type',
    schedule_conf             VARCHAR(128) DEFAULT NULL COMMENT 'Schedule configuration, value meaning depends on schedule type',
    misfire_strategy          VARCHAR(50)  NOT NULL DEFAULT 'DO_NOTHING' COMMENT 'Misfire strategy',
    executor_route_strategy   VARCHAR(50) DEFAULT NULL COMMENT 'Executor routing strategy',
    executor_handler          VARCHAR(255) DEFAULT NULL COMMENT 'Executor task handler',
    executor_param            VARCHAR(512) DEFAULT NULL COMMENT 'Executor task parameters',
    executor_block_strategy   VARCHAR(50) DEFAULT NULL COMMENT 'Block handling strategy',
    executor_timeout          INT NOT NULL DEFAULT 0 COMMENT 'Task execution timeout, unit: seconds',
    executor_fail_retry_count INT NOT NULL DEFAULT 0 COMMENT 'Number of failure retries',
    glue_type                 VARCHAR(50)  NOT NULL COMMENT 'GLUE type',
    glue_source               TEXT COMMENT 'GLUE source code',
    glue_remark               VARCHAR(128) DEFAULT NULL COMMENT 'GLUE remarks',
    glue_updatetime           DATETIME DEFAULT NULL COMMENT 'GLUE update time',
    child_jobid               VARCHAR(255) DEFAULT NULL COMMENT 'Subtask ID, multiple separated by commas',
    trigger_status            TINYINT NOT NULL DEFAULT 0 COMMENT 'Schedule status: 0-stopped, 1-running',
    trigger_last_time         BIGINT NOT NULL DEFAULT 0 COMMENT 'Last schedule time',
    trigger_next_time         BIGINT NOT NULL DEFAULT 0 COMMENT 'Next schedule time',
    PRIMARY KEY (id)
);

-- Job GLUE log table
CREATE TABLE xxl_job_logglue
(
    id          INT NOT NULL AUTO_INCREMENT,
    job_id      INT NOT NULL COMMENT 'Job, primary key ID',
    glue_type   VARCHAR(50) DEFAULT NULL COMMENT 'GLUE type',
    glue_source TEXT COMMENT 'GLUE source code',
    glue_remark VARCHAR(128) NOT NULL COMMENT 'GLUE remarks',
    add_time    DATETIME DEFAULT NULL COMMENT 'Add time',
    update_time DATETIME DEFAULT NULL COMMENT 'Update time',
    PRIMARY KEY (id)
);

-- Job execution log table
CREATE TABLE xxl_job_log
(
    id                        BIGINT NOT NULL AUTO_INCREMENT,
    job_group                 INT NOT NULL COMMENT 'Executor primary key ID',
    job_id                    INT NOT NULL COMMENT 'Job, primary key ID',
    executor_address          VARCHAR(255) DEFAULT NULL COMMENT 'Executor address, address of this execution',
    executor_handler          VARCHAR(255) DEFAULT NULL COMMENT 'Executor task handler',
    executor_param            VARCHAR(512) DEFAULT NULL COMMENT 'Executor task parameters',
    executor_sharding_param   VARCHAR(20) DEFAULT NULL COMMENT 'Executor task sharding parameter, format like 1/2',
    executor_fail_retry_count INT NOT NULL DEFAULT 0 COMMENT 'Number of failure retries',
    trigger_time              DATETIME DEFAULT NULL COMMENT 'Schedule-time',
    trigger_code              INT NOT NULL COMMENT 'Schedule-result',
    trigger_msg               TEXT COMMENT 'Schedule-log',
    handle_time               DATETIME DEFAULT NULL COMMENT 'Execution-time',
    handle_code               INT NOT NULL COMMENT 'Execution-status',
    handle_msg                TEXT COMMENT 'Execution-log',
    alarm_status              TINYINT NOT NULL DEFAULT 0 COMMENT 'Alarm status: 0-default, 1-no alarm needed, 2-alarm successful, 3-alarm failed',
    PRIMARY KEY (id),
    INDEX I_trigger_time (trigger_time),
    INDEX I_handle_code (handle_code),
    INDEX I_jobid_jobgroup (job_id, job_group),
    INDEX I_job_id (job_id)
);

-- Job execution log report
CREATE TABLE xxl_job_log_report
(
    id            INT NOT NULL AUTO_INCREMENT,
    trigger_day   DATETIME DEFAULT NULL COMMENT 'Schedule-time',
    running_count INT NOT NULL DEFAULT 0 COMMENT 'Running-log count',
    suc_count     INT NOT NULL DEFAULT 0 COMMENT 'Successful execution-log count',
    fail_count    INT NOT NULL DEFAULT 0 COMMENT 'Failed execution-log count',
    update_time   DATETIME DEFAULT NULL COMMENT 'Update time',
    PRIMARY KEY (id),
    UNIQUE INDEX i_trigger_day (trigger_day)
);

-- Schedule lock table
CREATE TABLE xxl_job_lock
(
    lock_name VARCHAR(50) NOT NULL COMMENT 'Lock name',
    PRIMARY KEY (lock_name)
);

-- System user table
CREATE TABLE xxl_job_user
(
    id         INT NOT NULL AUTO_INCREMENT,
    username   VARCHAR(50) NOT NULL COMMENT 'Account',
    password   VARCHAR(100) NOT NULL COMMENT 'Password encryption information',
    token      VARCHAR(100) DEFAULT NULL COMMENT 'Login token',
    role       TINYINT NOT NULL COMMENT 'Role: 0-ordinary user, 1-administrator',
    permission VARCHAR(255) DEFAULT NULL COMMENT 'Permissions: executor ID list, multiple separated by commas',
    PRIMARY KEY (id),
    UNIQUE INDEX i_username (username)
);

-- 初始化数据（移除反引号，适配MySQL兼容模式）
INSERT INTO xxl_job_group(id, app_name, title, address_type, address_list, update_time)
VALUES (1, 'xxl-job-executor-sample', 'General Executor Sample', 0, NULL, NOW()),
       (2, 'xxl-job-executor-sample-ai', 'AI Executor Sample', 0, NULL, NOW());

INSERT INTO xxl_job_info(id, job_group, job_desc, add_time, update_time, author, alarm_email,
                         schedule_type, schedule_conf, misfire_strategy, executor_route_strategy,
                         executor_handler, executor_param, executor_block_strategy, executor_timeout,
                         executor_fail_retry_count, glue_type, glue_source, glue_remark, glue_updatetime,
                         child_jobid)
VALUES (1, 1, 'Sample Job 01', NOW(), NOW(), 'XXL', '', 'CRON', '0 0 0 * * ? *',
        'DO_NOTHING', 'FIRST', 'demoJobHandler', '', 'SERIAL_EXECUTION', 0, 0, 'BEAN', '', 'GLUE code initialization',
        NOW(), ''),
       (2, 2, 'Ollama Sample Job 01', NOW(), NOW(), 'XXL', '', 'NONE', '',
        'DO_NOTHING', 'FIRST', 'ollamaJobHandler', '{
    "input": "Slow SQL problem analysis ideas",
    "prompt": "You are a R&D engineer, good at solving technical problems.",
    "model": "qwen3:0.6b"
}', 'SERIAL_EXECUTION', 0, 0, 'BEAN', '', 'GLUE code initialization',
        NOW(), ''),
       (3, 2, 'Dify Sample Job', NOW(), NOW(), 'XXL', '', 'NONE', '',
        'DO_NOTHING', 'FIRST', 'difyWorkflowJobHandler', '{
    "inputs":{
        "input":"Query the top three students in each subject of the class"
    },
    "user": "xxl-job",
    "baseUrl": "http://localhost/v1",
    "apiKey": "app-OUVgNUOQRIMokfmuJvBJoUTN"
}', 'SERIAL_EXECUTION', 0, 0, 'BEAN', '', 'GLUE code initialization',
        NOW(), '');

INSERT INTO xxl_job_user(id, username, password, role, permission)
VALUES (1, 'admin', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 1, NULL);

INSERT INTO xxl_job_lock (lock_name)
VALUES ('schedule_lock');

COMMIT;
