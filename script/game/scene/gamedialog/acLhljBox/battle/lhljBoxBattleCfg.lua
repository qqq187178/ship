----shipType=战舰类型（1/2/4/8/0/10/20/40/80/99=战列舰/潜艇/护卫舰/航母/全体//非战列舰/非潜艇/非护卫舰/非航母/特殊条件，针对效果类型单独定义）--{x,y}，其中x=1表示常规，2表示特战；y表示战舰类型1/2/4/8/0
lhljBoxBattleCfg = {
    zorder = {{21, 22,23,24,25,26,27}, {12, 11,10,9,8,7,6}},
    --左下战斗位配置 
    tankPos = {
        --左下
        {
            [1] = {
                pos = ccp(92.00, 623.00),
            },
            [2] = {
                pos = ccp(256.00, 640.00),
            },
            [3] = {
                pos = ccp(366.00, 742.00),
            },
            [4] = {
                pos = ccp(84.00, 758.00),
            },
            [5] = {
                pos = ccp(225.00, 748.00),
            },
            [6] = {
                pos = ccp(302.00, 861.00),
            },
            [7] = { -- 飞机
                pos = ccp(140.00, 883.00),
            },
        },
        --右上
        {
            [1] = {
                pos = ccp(557.00, 459.00),
            },
            [2] = {
                pos = ccp(413.00, 467.00),
            },
            [3] = {
                pos = ccp(269.00, 341.00),
            },
            [4] = {
                pos = ccp(550.00,341.00),
            },
            [5] = {
                pos = ccp(412.00, 341.00),
            },
            [6] = {
                pos = ccp(361.00, 236.00),
            },
            [7] = { -- 飞机
                pos = ccp(500.01, 229.00),
            },
        },
    },
    airMovePos = {
        [1] = {
            pos1 = ccp(-40, 1130),
            pos2 = ccp(675, 305),
        },
        [2] = {
            pos1 = ccp(-40, 1030),
            pos2 = ccp(675, 205),
        },
        [3] = {
            pos1 = ccp(-40, 930),
            pos2 = ccp(675, 105),
        },
        [4] = {
            pos1 = ccp(-40,830),
            pos2 = ccp(675, 5),
        },
        [5] = {
            pos1 = ccp(-200,790),
            pos2 = ccp(515, -35),
        },
        [6] = {
            pos1 = ccp(-40,735),
            pos2 = ccp(615, -35),
        },
       
    },
    zljdd = {
        --我方打敌方
        {   --1
            {dd = 2,scale = 0.98},
            {dd = 3,scale = 0.91},
            {dd = 3,scale = 0.85},
            {dd = 1,scale = 0.80},
            {dd = 2,scale = 0.86},
            {dd = 2,scale = 0.95},
            {dd = 1,scale = 0.85},
        },
        {   --2
            {dd = 3,scale = 0.87},
            {dd = 4,scale = 0.79},
            {dd = 3,scale = 0.77},
            {dd = 2,scale = 0.86},
            {dd = 3,scale = 0.85},
            {dd = 2,scale = 0.84},
            {dd = 2,scale = 1},
        },
        {   --3
            {dd = 3,scale = 0.86},
            {dd = 4,scale = 0.95},
            {dd = 2,scale = 0.85},
            {dd = 2,scale = 0.90},
            {dd = 2,scale = 0.84},
            {dd = 1,scale = 0.73},
            {dd = 1,scale = 0.79},
        },
        {   --4
            {dd = 1,scale = 0.79},
            {dd = 2,scale = 0.88},
            {dd = 2,scale = 0.92},
            {dd = 1,scale = 0.90},
            {dd = 1,scale = 0.76},
            {dd = 1,scale = 0.84},
            {dd = 1,scale = 0.98},
        },
        {   --5
            {dd = 2,scale = 0.89},
            {dd = 3,scale = 0.87},
            {dd = 2,scale = 0.85},
            {dd = 1,scale = 0.76},
            {dd = 2,scale = 0.91},
            {dd = 1,scale = 0.77},
            {dd = 1,scale = 0.87},
        },
        {   --6
            {dd = 2,scale = 0.95},
            {dd = 2,scale = 0.82},
            {dd = 1,scale = 0.76},
            {dd = 1,scale = 0.83},
            {dd = 1,scale = 0.76},
            {dd = 1,scale = 0.90},
            {dd = 1,scale = 0.97},
        },
    },
    hdldd = {
        {dd = 2,scale = 0.96},
        {dd = 3,scale = 0.95},
        {dd = 2,scale = 0.9},
        {dd = 1,scale = 0.83},
        {dd = 2,scale = 1},
        {dd = 1,scale = 0.82},
        {dd = 1,scale = 0.97},
    },
    sbwCfg = {
        {rota = -60,scx = 0.3,scy = 0.6,pos = ccp(-7,-15)},
        {rota = -60,scx = 0.3,scy = 0.6,pos = ccp(-9,-15)},
    },
    sbwHMCfg = {
        {rota = -60,scx = 0.4,scy = 0.83,pos = ccp(-10,-6)},
        {rota = -60,scx = 0.4,scy = 0.83,pos = ccp(-7,-4)},
    },
    --海德拉配置
    hdlCfg = {
        pos = ccp(452,343),scale = 0.68,hpPos = ccp(35,104),
        sbwCfg = {rota = 113,scx = 0.8,scy = 1.4,pos = ccp(10,-10)},
    }
}

