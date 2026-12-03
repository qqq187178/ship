TDTowerSpVo={}

function TDTowerSpVo:new(id, isMask)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    --炮塔列表：cid=炮塔id，
    -- type=炮塔类型（1=范围溅射，2=单体攻击，3=范围减速），
    -- imageId=炮塔图像id，
    -- needShip=解锁需要船id及数量，
    -- lvUpNeedRes=升级消耗的资源数量（{建造需要消耗数量，升到2级消耗数量，升到3级消耗数量}），
    -- composeGetRes=分解对应等级的炮塔返还的资源数量，
    -- dmg=每级炮塔每次攻击的伤害值，
    -- attackIntervalTime=每级炮塔每隔几秒攻击一次（造成一次伤害）
    -- ，attackRange=每级炮塔的攻击范围，
    -- attackNums=攻击目标数量（x=具体数量，0=在范围内的全体敌方），
    -- eValue=特殊效果参数---effect=1表示减速，怪物移动速度=怪物配置初始速度*（1-eValue），
    -- eValue2=特殊效果参数2，
    -- bulletSPerSec=炮弹每秒移动像素
    nc.cid=id
    nc.cellW=100
    nc.cfg=TDMapSceneVoApi:getTdCfg().casemateList[id]

    local lockTb=TDSelectChapterVoApi:getTowerLockTb()
    if nc.cfg.needShip==nil or (lockTb and lockTb[id]==1) then
        isMask=false
    end

    nc.colorType=nc.cfg.quality
    -- nc.pic = "td_card_tower"..nc.cfg.imageId..".png"
    nc.bkgStr="td_icon_bkg"..nc.cfg.quality..".png"
    nc.isSelecte=false

    nc.type=nc.cfg.type

    if isMask==true then
        nc.isLock=true
        local lockTb=TDSelectChapterVoApi:getTowerLockTb()
        if lockTb then
            for k,v in pairs(lockTb) do
                if id==v then
                    nc.isLock=false
                end
            end
        end
    end

    return nc
end
