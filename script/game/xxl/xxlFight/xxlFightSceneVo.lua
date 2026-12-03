xxlFightSceneVo={}

function xxlFightSceneVo:new(chapterId, soliderIdTb, propIdTb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- 当前携带士兵
    nc.soliderIdTb=soliderIdTb
    -- 当前携带道具
    nc.propIdTb=propIdTb
    
    -- 当前关卡配置
    nc.chapterCfg=sxrpgCfg.checkpointList[chapterId]
    -- 当前敌人排布Id
    nc.monsterIdTb=nc.chapterCfg.npc
    -- 当年前关卡颜色生成概率
    nc.colorRate=nc.chapterCfg.colorRate

    return nc
end