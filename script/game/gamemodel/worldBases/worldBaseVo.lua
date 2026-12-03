worldBaseVo={}

--type 1-5:5种资源  6:玩家   7:叛军/海盗  8名将试炼任务目标点  9军团领地（占格3*3）10-联合军演 100入侵军（国土保卫战）101异星怪兽 102火焰岛
--(boomPer玩家当前繁荣度百分比)
--bpic,apic  头像框   挂饰
--omegaTeamInfo 欧米伽小队的信息
--beDeathFightNum 玩家被死斗的次数

-- type==9的时候代表军团领地，未建造=(level=0,name=0)，建造中=(level=0,name>0)

function worldBaseVo:new(id,oid,name,type,level,x,y,ptEndTime,power,rank,pic,allianceName,heatTime,heatPoint,skinId,mineExp,richLv,allianceFlag,boomPer,bpic,apic,omegaTeamInfo,beDeathFightNum,wallId,userCard)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.id=id
    nc.oid=oid
    nc.name=name
    nc.x=x
    nc.y=y
    nc.type=type
    nc.level=level
    nc.ptEndTime=ptEndTime --保护结束时间（玩家）
    nc.power=power
    nc.rank=rank
    nc.pic=(pic==0 and 1 or pic)
    nc.bpic = (bpic and bpic ~= "") and bpic or nil 
    nc.apic = (apic and apic ~= "") and apic or nil
    nc.allianceName=allianceName
    --增加了富矿系统之后, 资源点的信息要加一个过期时间
    -- if(type~=6 and base.landFormOpen==1 and base.richMineOpen==1)then

    -- 屏蔽掉条件语句，因为现在基地也需要刷新，也需要设置过期时间
    nc.expireTime=base.serverTime + 300
    -- end
    
    --富矿系统的热度和上次刷新时间
    -- nc.heatTime=heatTime or 0
    -- nc.heatPoint=heatPoint or 0
    --富矿等级
    nc.richLv=richLv or 0
    -- 基地皮肤
    nc.skinId = skinId or 0
    -- 基地围墙
    nc.wallId = wallId or 0
    -- 玩家名片
    nc.userCard = userCard
    -- 玩家被死斗的次数
    nc.beDeathFightNum = beDeathFightNum or 0
    
    nc.mineExp=tonumber(mineExp)
    if base.minellvl==1 and base.wl==1 and mineExp then
        nc.curLv=worldBaseVoApi:getMineLvByBaseLevelAndExp(mineExp,level)
    else
        nc.curLv=level
    end

    -- 军团旗帜，table，里面有四个值
    nc.allianceFlag=allianceFlag

     --叛军的特殊处理
    if(nc.type==7)then
        nc.rebelIndex=tonumber(nc.name) or 1
        nc.hp=nc.rank
        nc.maxHp=nc.power
        local cfgIndex
        for k,v in pairs(rebelCfg.troops.tanklv) do
            if(nc.level<v)then
                cfgIndex=k - 1
                break
            end
        end
        if(cfgIndex==nil)then
            cfgIndex=#rebelCfg.troops.tanklv
        end
        nc.lvIndex=cfgIndex
        nc.name = getlocal("rebel_"..rebelCfg.troops.tankIcon[cfgIndex][nc.rebelIndex][2])
        nc.expireTime=nc.ptEndTime
    elseif(nc.type==8) then
        nc.hp=nc.rank--当前血量
        nc.maxHp=nc.power--最大血量
        nc.expireTime=nc.ptEndTime--过期时间
        nc.ownId = nc.oid--任务ID 
        local taskArr = Split(allianceName,"_")
        nc.hid=tostring(taskArr[1]) --任务对应的将领id 
        nc.color=tonumber(taskArr[2]) --任务的品阶
        nc.allianceId = tonumber(pic)
    elseif nc.type == 100 then
        nc.name=invaderVoApi:getRobotNameStr(name)
        nc.hp = nc.rank
        nc.maxHp = nc.power
        --初始后端未缓存数据，但是此时的血量一定是100%
        if nc.hp == 0 then
            nc.hp = 1--初始化1只是代表还没有被打死并且在tick中不会因为hp<=0而被清掉，具体血量在玩家打开详情面板时重新请求后端
        end
        if nc.maxHp == 0 then
            nc.maxHp = 1
        end
        if invaderVoApi then
            nc.expireTime = invaderVoApi:getInvaderDisappearTime()
        end
        nc.ptEndTime = nc.expireTime
    elseif nc.type == G_landType_omegaTeam then
        if omegaTeamInfo then
            nc.omegaTeamInfo = omegaTeamInfo
        end
    elseif nc.type == G_landType_YbtzMonster then
        nc.expireTime=nc.ptEndTime--过期时间
        nc.ownerUid = nc.oid
        nc.ownerName = nc.name
        if omegaTeamInfo then
            nc.infoStation = omegaTeamInfo
        end
    elseif nc.type == G_landType_YbtzBoss then
        nc.expireTime=nc.ptEndTime--过期时间
        if omegaTeamInfo then
            nc.infoStation = omegaTeamInfo
        end
    elseif nc.type == G_landType_acYxcb then
        nc.expireTime=nc.ptEndTime--过期时间
        if omegaTeamInfo then
            nc.yxcbLandInfo = omegaTeamInfo
        end
    elseif nc.type==G_landType_infoStation_t1 or nc.type==G_landType_infoStation_t2 or nc.type==G_landType_infoStation_t3 or nc.type==G_landType_infoStation_t4 or nc.type==G_landType_acYlc_t1 or nc.type==G_landType_acYlc_t2 or nc.type==G_landType_acYlc_t3 or nc.type == G_landType_acYlbd then
        -- 公用这个位置来传参数
        if omegaTeamInfo then
            nc.infoStation = omegaTeamInfo
        end
    end
    
    if boomPer then
        nc.boomPer = boomPer
    end
    return nc
end