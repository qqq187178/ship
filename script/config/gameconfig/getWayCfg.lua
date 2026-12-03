-- 前端用的一个获取途径的配置 （一些系统道具的获取途径）
-- mechaGame -- 界面跳转的判断条件  wayTitle -- 标题 wayDesc -- 标题  switchKey -- 开关 pLevelLimit -- 玩家等级限制
getWayCfg={
    [1]={ -- 机甲抢夺玩法
        key="mechaGame",
        wayTitle="mechaGame_getTitle",
        wayDesc="mechaGame_getDesc",
        switchOpenFlag=mechaGameVoApi:checkSwitchOpen(),
        pLevelLimit=mechaGameVoApi:getConfig("levelLimit"),
    },
}

