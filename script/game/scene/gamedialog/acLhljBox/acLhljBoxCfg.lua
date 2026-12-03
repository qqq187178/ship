acLhljBoxCfg = {
    -- 装备位的一些配置
    equipCfg = {
        [1] = {
            pos = ccp(107, 605.50),
            isFlipX = true, -- 品质底图反转
            unLockImg = "ac_lhlj_shipLock2.png"
        },
        [2] = {
            pos = ccp(107, 526.50),
            isFlipX = true,
            unLockImg = "ac_lhlj_shipLock2.png"
        },
        [3] = {
            pos = ccp(242, 486.50),
            isFlipX = false,
            unLockImg = "ac_lhlj_shipLock1.png"
        },
        [4] = {
            pos = ccp(398, 486.50),
            isFlipX = true,
            unLockImg = "ac_lhlj_shipLock2.png"
        },
        [5] = {
            pos = ccp(532, 526.50),
            isFlipX = false,
            unLockImg = "ac_lhlj_shipLock1.png"
        },
        [6] = {
            pos = ccp(532.50, 605.5),
            isFlipX = false,
            unLockImg = "ac_lhlj_shipLock1.png"
        },
        [7] = { -- 飞机
            pos = ccp(532.50, 447.5),
            isFlipX = false,
            unLockImg = "ac_lhlj_shipLock3.png"
        },
        [8] = { -- 航母
            pos = ccp(320, 566.5),
            isFlipX = false,
            isHM = true,
            unLockImg = "ac_lhlj_shipBigLock.png"
        }
    },
    -- 配件位的一些配置
    accessoryCfg = {
        [1] = { -- 导弹
            pos = ccp(65, 709.50),
            isFlipX = false,
            eqBgType = 2, -- 品质底图反转
            unLockImg = "ac_lhlj_pjLock1.png"
        },
        [2] = { -- 电台
            pos = ccp(143, 709.50),
            eqBgType = 1,
            isFlipX = true,
            unLockImg = "ac_lhlj_pjLock2.png"
        },
        [3] = { -- 发动机
            pos = ccp(206, 669.50),
            eqBgType = 1,
            isFlipX = false,
            unLockImg = "ac_lhlj_pjLock3.png"
        },
        [4] = { -- 雷达
            pos = ccp(284, 669.50),
            eqBgType = 2,
            isFlipX = false,
            unLockImg = "ac_lhlj_pjLock1.png"
        },
        [5] = { -- 瞄准镜
            pos = ccp(355, 669.50),
            eqBgType = 2,
            isFlipX = false,
            unLockImg = "ac_lhlj_pjLock1.png"
        },
        [6] = { -- 炮弹
            pos = ccp(433, 669.50),
            eqBgType = 1,
            isFlipX = true,
            unLockImg = "ac_lhlj_pjLock2.png"
        },
        [7] = { -- 枪械
            pos = ccp(497, 709.50),
            eqBgType = 1,
            isFlipX = false,
            unLockImg = "ac_lhlj_pjLock3.png"
        },
        [8] = { -- 装甲
            pos = ccp(575, 709.50),
            eqBgType = 2,
            isFlipX = false,
            unLockImg = "ac_lhlj_pjLock1.png"
        }
    },

    shipAniCfg = {
        [1] = {
            pos = ccp(200, 412)
        },
        [2] = {
            pos = ccp(16,374)
        },
        [3] = {
            pos = ccp(66, 252)
        },
        [4] = {
            pos = ccp(386, 355)
        },
        [5] = {
            pos = ccp(418,252)
        },
        [6] = {
            pos = ccp(219, 223)
        },
        [8] = {
            pos = ccp(201, 309),
            isHM = true,
        }
    },
    hmshPos = {
        ["a10031"] = ccp(119, 72),
        ["a10032"] = ccp(125, 68),

        ["a10133"] = ccp(109, 58),
        ["a10134"] = ccp(104, 63),

        ["a10135"] = ccp(110, 60),
        ["a10136"] = ccp(110, 60),

        ["a10137"] = ccp(110, 60),
        ["a10138"] = ccp(116, 65),

        ["a10233"] =  ccp(116, 65),
        ["a10234"] = ccp(114, 62),

        ["a10235"] = ccp(116, 65),
        ["a10236"] = ccp(116, 61),

        ["a10237"] = ccp(116, 67),
        ["a10238"] = ccp(110, 64),
    },
    --入港后要进行的引导 key = 当前入港的指引步骤 value = 下一步要走的引导 当前入港就跳过了 下一步也就不执行了 338 351
    addShipAfterGuide = {[338] = 351,[356] = 359},
    --装备后要进行的引导
    useEquipAfterGuide = {[354] = 355,[365] = 366,},
    --上阵战舰后要执行的引导
    useShipAfterGuide = {[342] = 352,[368] = 369},
    --点完奖励要执行的引导
    clickAfterGuide = {},
}

