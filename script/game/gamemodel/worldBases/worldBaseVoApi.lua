require "luascript/script/config/gameconfig/baseSkinCfg"
worldBaseVoApi={
    allBaseByArea={},  --key:区域X*1000+区域Y  value:worldBaseVo  区域划分  1000*1000像素为一个区域
    showSkinFlag = nil, -- 显示基地皮肤外观的标记

    needRefreshMine=false, --是否刷新矿点数据
    goldmineFlag=false, --标识是否已经请求过金矿数据(玩家登陆第一次请求世界数据时用来请求金矿数据的标识)

    skcount=0, --检测时间内的扫矿次数
    illegalSaok=false, --不合法扫矿的标记
    sktime=0, --检测不合法扫矿结束时间
    searchFlag=false, --是否是输入坐标搜索的操作
}

--根据地图坐标获取Vo,不是像素坐标
function worldBaseVoApi:getBaseVo(x,y)
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY]~=nil then
         return self.allBaseByArea[areaX*1000+areaY][x*1000+y]
    end
    return nil
end

--获取攻击该坐标的地面所获得的增益配置
function worldBaseVoApi:getAttackGroundCfg(x,y)
    require "luascript/script/config/gameconfig/worldGroundCfg"
    if(x==playerVoApi:getMapX() and y==playerVoApi:getMapY())then
        return worldGroundCfg[6]
    else
        local pos=self:getAttackPosition(x,y,playerVoApi:getMapX(),playerVoApi:getMapY())
        local attackPosX=x+pos[1]
        local attackPosY=y+pos[2]
        local type=self:getGroundType(attackPosX,attackPosY)
        return worldGroundCfg[type]
    end
end

--根据坐标获取该片土地的地形
function worldBaseVoApi:getGroundType(x,y)
    local baseVo=self:getBaseVo(x,y)
    --如果是玩家基地或者矿点的话, 那么是固定地形不走算法
    if(baseVo~=nil and baseVo.type and baseVo.type~=7 and baseVo.type~=8 and baseVo.type~=G_landType_alienMoster and baseVo.type~=G_landType_fireLand and baseVo.type~=G_landType_omegaTeam  and baseVo.type~=G_landType_infoStation_t1  and baseVo.type~=G_landType_infoStation_t2 and baseVo.type~=G_landType_infoStation_t3 and baseVo.type~=G_landType_infoStation_t4 and baseVo.type~=G_landType_acYlc_t1 and baseVo.type~=G_landType_acYlc_t2 and baseVo.type~=G_landType_acYlc_t3 and baseVo.type~=G_landType_acYlbd and baseVo.type~=G_landType_YbtzMonster and baseVo.type~=G_landType_YbtzBoss and baseVo.type~=G_landType_acYxcb) then
        if baseVo.type==9 or baseVo.type == 100 then
            return 6
        else
            return tonumber(baseVo.type)
        end
    else
        if(x<1 or x>600 or y<1 or y>600)then
            return nil
        end
        local groundType=math.floor(y*(y*4.6+1.5)+x*(x*3.8+1.9)+y*x*4.3)%5+1
        return groundType
    end
end

function worldBaseVoApi:showGroundTypeDetail(layerNum,gType,groundX,groundY)
    if(gType)then
        local tabStr={}
        local tabColor={}
        local td=smallDialog:new()
        require "luascript/script/config/gameconfig/worldGroundCfg"
        local attackCfg=worldGroundCfg[gType]
        for k,v in pairs(attackCfg.attType) do
            local valueStr
            if(attackCfg.attValue[k]>0)then
                valueStr="+"..attackCfg.attValue[k]
                table.insert(tabColor,1,G_ColorGreen)
            else
                valueStr=attackCfg.attValue[k]
                table.insert(tabColor,1,G_ColorRed)
            end
            table.insert(tabColor,1,G_ColorWhite)
            table.insert(tabStr,1,getlocal("world_ground_effect_"..v).." "..valueStr.."%")
            table.insert(tabStr,1,"\n")
        end
        local gNameStr = getlocal("world_ground_name_"..gType)
        if groundX and groundY then
            gNameStr = gNameStr .. " ("..groundX..","..groundY..")"
        end
        local gPicName = gType==nil and "world_ground_0.png" or "world_ground_"..gType..".png"
        local dialog=td:initWorldGroundDetail("PanelPopup.png",CCSizeMake(500,400),layerNum,tabStr,G_getLS(22,18),tabColor,gNameStr,gPicName)
        sceneGame:addChild(dialog,layerNum)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_ground_no_ground"),30)
    end
end

--获取发起攻击的地点的坐标差值
--param targetX targetY: 目标的坐标
--param originX originY: 进攻方的坐标
--return 一个table, 内容是攻击地点坐标与目标坐标的差值,一共有8个值, [-1,-1],[0,-1][1,-1],[-1,0],[1,0],[-1,1],[0,1],[1,1], 分别表示1-9这八个方向(5除外，因为5表示目标本身)
function worldBaseVoApi:getAttackPosition(targetX,targetY,originX,originY)
    local deltaX=targetX - originX
    local deltaY=targetY - originY
    local absDeltaX=math.abs(deltaX)
    local absDeltaY=math.abs(deltaY)
    local dirX,dirY
    if(deltaX<0)then
        if(absDeltaX*2.5>absDeltaY)then
            dirX=1
        else
            dirX=0
        end
    else
        if(absDeltaX*2.5>absDeltaY)then
            dirX=-1
        else
            dirX=0
        end
    end
    if(deltaY<0)then
        if(absDeltaY*2.5>absDeltaX)then
            dirY=1
        else
            dirY=0
        end
    else
        if(absDeltaY*2.5>absDeltaX)then
            dirY=-1
        else
            dirY=0
        end
    end
    return {dirX,dirY}
end

--判断进攻的方向
--param targetX targetY: 目标的坐标
--param originX originY: 进攻方的坐标
--return 方向1-9
function worldBaseVoApi:getAttackDirection(targetX,targetY,originX,originY)
    local attackPos=self:getAttackPosition(targetX,targetY,originX,originY)
    local dirX=attackPos[1]
    local dirY=attackPos[2]
    if(dirX==-1)then
        if(dirY==-1)then
            return 1
        elseif(dirY==0)then
            return 4
        else
            return 7
        end
    elseif(dirX==0)then
        if(dirY==-1)then
            return 2
        else
            return 8
        end
    else
        if(dirY==-1)then
            return 3
        elseif(dirY==0)then
            return 6
        else
            return 9
        end
    end
end

function worldBaseVoApi:removeBaseVo(x,y)
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY]~=nil then
         self.allBaseByArea[areaX*1000+areaY][x*1000+y]=nil
    end
end

-- 在大地图上初始化新增的地块 mid 地块唯一id
function worldBaseVoApi:addMapObj(x, y, landType, mid, pt, omegaTeamInfo)
    -- 在该坐标添加假数据worldBaseVo（数据）
    local midTemp = 1010101
    if mid then
        midTemp = mid
    end
    worldBaseVoApi:add(midTemp, 0, "", landType, 0, x, y, pt, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, omegaTeamInfo)
    -- 在该坐标添加假的精灵（显示）
    worldScene:addCurShowBaseForRefreshMap(x, y)
    -- 只有数据层和显示层在该坐标都有数据，mineChange才能刷新该点的数据和显示
    eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=x, y=y}})
end

function worldBaseVoApi:add(id,oid,name,type,level,x,y,pt,power,rank,pic,alliance,heatTime,heat,skinId,mineExp,richLv,allianceFlag,boomPer,bpic,apic,omegaTeamInfo,beDeathFightNum,wallId,userCard)
    local allianceName
    if alliance and tostring(alliance)~="0" then
        allianceName=tostring(alliance)
    end
    --如果是非法扫矿的话，将富矿等级改为0（不显示富矿）
    if self.illegalSaok==true then
        richLv=0
    end
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY]==nil then
        self.allBaseByArea[areaX*1000+areaY]={}
    end

    if self.allBaseByArea[areaX*1000+areaY][x*1000+y]==nil then
        self.allBaseByArea[areaX*1000+areaY][x*1000+y]=worldBaseVo:new(id,oid,name,type,level,x,y,pt,power,rank,pic,allianceName,heatTime,heat,skinId,mineExp,richLv,allianceFlag,boomPer,bpic,apic,omegaTeamInfo,beDeathFightNum,wallId,userCard)
    else
        local baseVo = self.allBaseByArea[areaX*1000+areaY][x*1000+y]
        if baseVo.type == G_landType_omegaTeam and (baseVo.omegaTeamInfo and baseVo.omegaTeamInfo.eTs > base.serverTime) then -- 这个点上已经有欧米伽小队并且没过期
        else
        -- if self.allBaseByArea[areaX*1000+areaY][x*1000+y].id==id then
            self.allBaseByArea[areaX*1000+areaY][x*1000+y].id=nil
            self.allBaseByArea[areaX*1000+areaY][x*1000+y]=worldBaseVo:new(id,oid,name,type,level,x,y,pt,power,rank,pic,allianceName,heatTime,heat,skinId,mineExp,richLv,allianceFlag,boomPer,bpic,apic,omegaTeamInfo,beDeathFightNum,wallId,userCard)
        -- end
        end
    end
end

--根据区域坐标获取当前区域的基地数据
function worldBaseVoApi:getBasesByArea(areaIndex)
    local areaTb=self.allBaseByArea[areaIndex]
    if(areaTb)then
        for k,vo in pairs(areaTb) do
            if(vo and vo.expireTime and base.serverTime>vo.expireTime)then
                areaTb = nil
                self.allBaseByArea[areaIndex]=nil
                break
            end
        end
    end
    return areaTb
end

function worldBaseVoApi:toPiexl(point)
    return ccp((2*point.x-1)*80,60+100*point.y)
end

function worldBaseVoApi:clear()
    for k,v in pairs(self.allBaseByArea) do
         v=nil
    end
    self.allBaseByArea={}
    self.showSkinFlag = nil
    self.needRefreshMine=false
    self.hasRequest=false
    self.goldmineFlag=false
    self.sktime=0
    self.skcount=0
    self.illegalSaok=false
    self.searchFlag=false
end

--更新已显示地块的状态
--type 变化类型
function worldBaseVoApi:updateBaseStatus(type,data)
    local buid=data.uid or data.baseUid
    --if buid==nil or buid==playerVoApi:getUid() then
    if type<=3 and (data.uid==nil or data.uid==playerVoApi:getUid()) then
         do
              return  --自己不处理自己发出去的数据
         end
    end
	if type==1 then			--加保护
		local uid=data.uid
		local name=data.name
		local baseX=data.x
		local baseY=data.y
		local endTime=data.endTime
        if endTime>base.serverTime then
            worldScene:addProtect(baseX,baseY,uid,endTime,name)
        end
	elseif type==2 then		--移除保护
        print("通知移除保护")
		local uid=data.uid
        local name=data.name
		local baseX=data.x
		local baseY=data.y
		local endTime=data.endTime
        if endTime<=base.serverTime then
            self:updateBaseVoProtectEndTime(baseX,baseY,endTime)
            worldScene:removeProtect(baseX,baseY,uid,name)
        end
    elseif type==3 then		--搬家
        local uid=data.uid
		local oldx=data.oldx
		local oldy=data.oldy
        local newx=data.newx
        local newy=data.newy
        worldScene:changeBaseRandom(oldx,oldy,newx,newy,uid,data)
    elseif type==4 then		--创建公会
        local uid=data.baseUid
        local baseX=data.x
        local baseY=data.y
        local aName=data.allianceName
        worldScene:updateAllianceName(baseX,baseY,uid,aName)
    elseif type==5 then		--退出军团
        local uid=data.baseUid
        local baseX=data.x
        local baseY=data.y
        local aName=data.allianceName
        worldScene:updateAllianceName(baseX,baseY,uid,aName)
    elseif type==6 then		--踢出军团
        local uid=data.baseUid
        local baseX=data.x
        local baseY=data.y
        local aName=data.allianceName
        worldScene:updateAllianceName(baseX,baseY,uid,aName)
    elseif type==7 then		--加入军团
        local uid=data.baseUid
        local baseX=data.x
        local baseY=data.y
        local aName=data.allianceName
        worldScene:updateAllianceName(baseX,baseY,uid,aName)
    elseif type==8 then		--修改军团名称
        local uid=data.baseUid
        local baseX=data.x
        local baseY=data.y
        local aName=data.allianceName
        worldScene:updateAllianceName(baseX,baseY,uid,aName)
    elseif type==10 then --矿点升级功能（世界地图中某一矿点数据发生变化）
        local mid = data.mid
        local mineX = data.mineX
        local mineY = data.mineY
        local mineExp = data.mineExp
        self:updateMineData(mid,mineX,mineY,mineExp)
        self.needRefreshMine=true
    elseif type>=150 and type<=155 then
        -- 自己发的，不再处理
        if data.sender~=playerVoApi:getUid() then
            if type==150 then -- 接收到有军团领地变更地址
                if data.status==0 then 
                    -- 军团新领地
                    worldScene:createAllianceDomain(data)
                    -- 军团旧领地
                    worldScene:removeAllianceDomain(data.old)
                    -- 恢复旧矿点
                    worldScene:recoverAllianceDomainMine(data.originalMine)
                    -- 小地图需要刷新
                    allianceDomainVoApi:setNeedRefreshMiniMap(true)
                end
            elseif type==151 then -- 接收到有军团领地建造建筑,单个建筑刷新
                worldScene:refreshAllianceDomainBuilding(data)
            elseif type==152 then -- 领地建筑创建完成，刷新建筑
                worldScene:refreshAllianceDomainBuilding(data)
            elseif type==153 then -- 领地挂起，移除领地
                worldScene:removeAllianceDomain(data)
                worldScene:recoverAllianceDomainMine(data)
                -- 小地图需要刷新
                allianceDomainVoApi:setNeedRefreshMiniMap(true)
            elseif type==154 then -- 领地着火或损毁
                allianceDomainVoApi:updateBuildStatusOfWar(data[1],data[2])
                if data[2]==2 then -- 建筑损毁，添加系统公告
                    local tAllianceName,tBuildLevel=allianceDomainVoApi:getAllianceDataByMapId(data[1])
                    if tAllianceName and tBuildLevel and data[3] then
                        local buildName = G_getIslandName(9,data[3],nil,nil,tBuildLevel)
                        local params={subType=4,contentType=3,message={key=getlocal("allianceDomain_war_build_destroy_message",{tAllianceName,buildName}),param={}},ts=base.serverTime}
                        chatVoApi:addChat(1,0,"",0,"",params,base.serverTime)
                    end
                end
            elseif type==155 then -- 基地打飞
                if worldScene and data[1] and data[2] then
                    if base.allianceDomainWar==1 and base.baseAttackFly==1 and allianceDomainVoApi:getDomainWarStatus()==2 then 
                        if allianceDomainVoApi:checkOtherBaseInDomain(data[1][1],data[1][2]) then
                            worldScene:baseFlyHandler(data[1][1],data[1][2],data[2][1],data[2][2])
                        end
                    end
                end
            end
        end
	end
end

--获取富矿等级
--param occupied: 是否被占领, true or false
--param heatTime: 后台传回来的上次结算热度的时间
--param heatPoint: 矿点的热度经验
--param calculateTime: 要计算等级的时间戳, 因为有可能需要的等级是矿点几天前的等级, 而不是矿点现在的等级, 所以要加这样一个参数
function worldBaseVoApi:getRichMineLv(occupied,heatTime,heatPoint,calculateTime)
    if(base.landFormOpen~=1 or base.richMineOpen~=1)then
        return 0
    end
    require "luascript/script/config/gameconfig/mapHeatCfg"
    local realPoint
    --被占领的情况下直接用经验算等级
    if(occupied)then
        realPoint=heatPoint
    --没被占领的情况下先算衰减再算等级
    else
        local time
        if(calculateTime)then
            time=calculateTime
        else
            time=base.serverTime
        end
        if(heatTime > time)then
            heatTime=time
        end
        local heatDecrease=(time - heatTime)/mapHeatCfg.pointDecrSpeed
        realPoint=heatPoint - heatDecrease
    end
    if(realPoint<0)then
        realPoint=0
    end
    local lv
    local lvLength=#(mapHeatCfg.point4Lv)
    for i=1,lvLength do
        if(realPoint<mapHeatCfg.point4Lv[i])then
            lv=i-1
            break
        end
    end
    if(lv==nil)then
        lv=lvLength
    end
    return lv
end

--获取富矿的开采倍率加成
--param lv: 用上面的getRichMineLv方法计算得到的富矿等级
--return: 加成倍率, eg: 1.1, 2, 2.5
function worldBaseVoApi:getRichMineAdd(lv)
    require "luascript/script/config/gameconfig/mapHeatCfg"
    if(mapHeatCfg.resourceSpeed[lv])then
        return 1 + mapHeatCfg.resourceSpeed[lv]
    else
        return 1
    end
end

--根据富矿等级获取富矿颜色
--param lv: 富矿热度等级
--return: 一个ccc3颜色
function worldBaseVoApi:getRichMineColorByLv(lv)
    if(lv==1)then
        return ccc3(34,208,0)
    elseif(lv==2)then
        return ccc3(53,137,253)
    elseif(lv==3)then
        return ccc3(184,81,255)
    elseif(lv==4)then
        return ccc3(255,192,71)
    end
    return G_ColorWhite
end

-- 获取基地皮肤图片的名称
-- param baseVo: 据点的数据
function worldBaseVoApi:getBasePicName(baseVo)
    if baseVo==nil then
        do return end
    end
    -- 据点类型：1~5是矿点  6是基地 8名将试炼任务目标点
    local bType = baseVo.type
    -- 默认图片
    local picName
    if bType==9 then
        return self:getAllianceBaseFloorName(baseVo.name)
    elseif bType == 8 then
        picName = heroTrialVoApi:getTrialPointIcon(baseVo.level)
    elseif bType == 100 then
        picName = "invader_boat_"..baseVo.level..".png"
    elseif bType == G_landType_alienMoster then
        picName = alienMonsterVoApi:getMonsterPic(baseVo,1)
    elseif bType == G_landType_fireLand then
        picName = "fireLandBuild.png"
    elseif bType > 0 then
        picName = "world_island_"..bType..".png"
    end
    -- 矿点或者军衔皮肤没开放
    if bType~=6 then
        return picName
    end
    -- 判断军衔皮肤开关
    if base.baseSkinSwitch==1 then
        -- 军衔皮肤
        require "luascript/script/config/gameconfig/rankCfg"
        local rankLv = baseVo.rank
        local cfg = rankCfg.rank[rankLv]
        if cfg then
            if cfg.skinId then
                picName = "world_island_"..baseVo.type.."_"..cfg.skinId..".png"
            end
        end
    end
    -- 判断前端游戏开关,关闭或显示道具皮肤,无法影响军衔皮肤
    if self:getShowSkinFlag()==false then
        return picName
    end
    -- 道具皮肤
    local skinId = baseVo.skinId
    if skinId>0 then
        if baseSkinCfg[skinId] then
            -- picName = baseSkinCfg[skinId].pic
            return baseSkinCfg[skinId].pic,baseSkinCfg[skinId].id
        end
    end
    return picName
end

function worldBaseVoApi:getBaseWallId(baseVo)
    if baseVo==nil then
        do return end
    end
     -- 基地围墙
     local wallId = baseVo.wallId
     if wallId>0 then
         if baseWallCfg.main[wallId] then
             return baseWallCfg.main[wallId].id
         end
     end
end

-- 刷新
function worldBaseVoApi:refreshBaseData()
    -- print("refresh",tonumber(playerVoApi:getMapX()),tonumber(playerVoApi:getMapY()))
    eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=tonumber(playerVoApi:getMapX()),y=tonumber(playerVoApi:getMapY())}})
end

-- 显示所有基地皮肤外观
-- param refresh:是否刷新基地外观
function worldBaseVoApi:showBaseSkin(refresh)
    self.showSkinFlag = true
    if refresh then
        -- self:clear() -- 此处清理所有海岛的数据，需要重新请求
        self.showSkinFlag = true
        self:refreshBaseData()
    end
end

-- 隐藏所有基地皮肤外观
-- param refresh:是否刷新基地外观
function worldBaseVoApi:hideBaseSkin(refresh)
    self.showSkinFlag = false
    if refresh then
        -- self:clear()  -- 此处清理所有海岛的数据，需要重新请求
        self.showSkinFlag = false
        self:refreshBaseData()
    end
end

-- 获取当前游戏设置 是否显示基地装扮
function worldBaseVoApi:getShowSkinFlag()
    if self.showSkinFlag==nil then
        self.showSkinFlag = CCUserDefault:sharedUserDefault():getIntegerForKey(G_local_showBaseSkin)==2 and true or false
    end
    return self.showSkinFlag
end

--根据地图坐标获取Vo,不是像素坐标
function worldBaseVoApi:setBaseExpireTime(x,y,time)
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][x*1000+y] then
        self.allBaseByArea[areaX*1000+areaY][x*1000+y].expireTime = time
    end
end

-- 异星怪兽 标记已被击杀
function worldBaseVoApi:setMonsterIsKill(x,y)
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][x*1000+y] then
        self.allBaseByArea[areaX*1000+areaY][x*1000+y].monsterIsKill = 1
    end
end

function worldBaseVoApi:isNeedRefreshMine()
    return self.needRefreshMine
end

function worldBaseVoApi:setRefreshMineFlag(flag)
    self.needRefreshMine=flag
end

--更新指定矿点的数据
function worldBaseVoApi:updateMineData(mineId,mineX,mineY,mineExp)
    local areaX,areaY = self:getWorldBaseAreaXY(mineX,mineY)
    if self.allBaseByArea[areaX*1000+areaY][mineX*1000+mineY] ~=nil and self.allBaseByArea[areaX*1000+areaY][mineX*1000+mineY].id==mineId then
        local baseLv=self.allBaseByArea[areaX*1000+areaY][mineX*1000+mineY].level
        if base.minellvl==1 and base.wl==1 then
            self.allBaseByArea[areaX*1000+areaY][mineX*1000+mineY].curLv=self:getMineLvByBaseLevelAndExp(mineExp,baseLv)
        end
    end
end

function worldBaseVoApi:getBaseResPicName(resType)
    local resIconName
    if(resType==1)then
        resIconName="IconCopper.png"
    elseif(resType==2)then
        resIconName="IconOil.png"
    elseif(resType==3)then
        resIconName="IconIron.png"
    elseif(resType==4)then
        resIconName="IconOre.png"
    elseif(resType==5)then
        resIconName="IconCrystal-.png"
    end

    return resIconName
end

--根据矿点当前的经验值和基础等级计算当前等级
function worldBaseVoApi:getMineLvByBaseLevelAndExp(totalExp,baseLv)
    local curLv=baseLv
    --先判断baseLv是否大于世界等级，如果大于则不升级
    if base.wl==1 and base.minellvl==1 then
        local worldLv=playerVoApi:getWorldLv()
        if baseLv<=worldLv then
            --根据当前经验和基础等级计算矿产当前等级
            local playerMaxLv=playerVoApi:getMaxLvByKey("roleMaxLevel")
            local lvCfg=goldMineCfg.mineLvl[playerMaxLv]
            if lvCfg then
                local maxLv=lvCfg[baseLv]
                local expCfg=goldMineCfg.mineLvlExp[baseLv]
                if expCfg and maxLv then
                    local addLv=0
                    for k,v in pairs(expCfg) do
                        if tonumber(v)<tonumber(totalExp) then
                            addLv=addLv+2
                        else
                            do break end
                        end
                    end
                    curLv=curLv+addLv
                    if curLv>maxLv then
                        curLv=maxLv
                    end
                end
            end
        end
    end
    return curLv
end

function worldBaseVoApi:getBaseResKey(resType)
    local key
    if resType==1 then
        key="r1"
    elseif resType==2 then
        key="r2"
    elseif resType==3 then
        key="r3"
    elseif resType==4 then
        key="r4"
    elseif resType==5 then
        key="gold"       
    end

    return key
end

function worldBaseVoApi:getMineNameByType(resType)
    local name=""
    if resType==1 then
        name=getlocal("metal")
    elseif resType==2 then
        name=getlocal("oil")
    elseif resType==3 then
        name=getlocal("silicon")
    elseif resType==4 then
        name=getlocal("uranium")
    elseif resType==5 then
        name=getlocal("money")
    end
    return name
end

-- 获取采集速度的buff
function worldBaseVoApi:getSpeedWithBuff(baseSpeed, pos, mineType)
    local speed = baseSpeed

    --区域战buff
    if localWarVoApi then
        local buffType=5
        local buffTab=localWarVoApi:getSelfOffice()
        if G_getHasValue(buffTab,buffType)==true then
            local addPercent = G_getLocalWarBuffValue(buffType)
            speed = speed + speed*addPercent
        end
    end

    -- 公海领地
    local domainBuff = allianceDomainVoApi:getCollectBuff(pos)
    if domainBuff and domainBuff > 0 then
        speed = speed + speed*domainBuff
    end

    -- 个人技能加成
    local skillAdd=skillVoApi:getSkillAddPerById("s201")
    if skillAdd and skillAdd > 0 then
        speed = speed + speed*skillAdd
    end

    -- 战争塑像
    local addPercent = 0
    local tmp,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("colloctSpeed")
    if skillBuff and skillBuff.colloctSpeed and skillBuff.colloctSpeed > 0 then
        addPercent = addPercent + skillBuff.colloctSpeed
    end
    -- 基地皮肤加成
    if base.baseSkinSwitch2 == 1 then
        local buffValue = baseSkinVoApi:getBuffValueByKey("colloctSpeed")
        if buffValue and buffValue > 0 then
            addPercent = addPercent + buffValue
        end
    end
    -- 基地围墙
    if G_checkSwitchOpen("baseWallSwitch") == 1 then
        local buffValue = baseWallVoApi:getBuffValueByKey("colloctSpeed")
        if buffValue and buffValue > 0 then
            addPercent = addPercent + buffValue
        end
    end
    -- 称号系统
    if roleTitleVoApi:checkOpen() then
        local buffValue = roleTitleVoApi:getBuffColletSpeed()
        if buffValue and buffValue > 0 then
            addPercent = addPercent + buffValue
        end
    end
    speed = speed + speed*addPercent

    --国土保卫战期间buff
    if invaderVoApi then
        local buffEffected = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_3)
        if buffEffected == true then
            local buffValueCfg = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_3)
            speed = speed - speed*buffValueCfg
        end
    end

    -- b55 采集速度增加
    local addBuff = 0
    local speedBuff = G_addBuff("b55")
    if speedBuff and speedBuff > 0 then
        addBuff = addBuff + speedBuff
    end

    -- 跨平台战
    local platWarRankBuff = platWarVoApi:getCollectBuff()
    if platWarRankBuff and platWarRankBuff > 0 then
        addBuff = addBuff + platWarRankBuff
    end

    -- 天梯科技
    if mineType and mineType >= 1 and mineType <= 5 then
        local otherBuff = G_addBuff("b102_"..mineType) or 0
        addBuff = addBuff + otherBuff
    end

    -- 王者之争科技
    if kingBattleVoApi:isOpen() == true then
        addBuff = addBuff + kingBattleVoApi:getTechValue("t204")
    end
    
    -- 战地孤岛加成
    if warLandVoApi:checkOpen() == true then
        addBuff = addBuff + warLandVoApi:getCollectSpeed()
    end
   
    if(addBuff>0)then
        speed=speed + speed*addBuff
    end

    return speed
end

--获取该矿点资源
function worldBaseVoApi:getMineResContent(mineType,level,richLv,goldMineLv,isShowBg,attackVo,paramTb)
    if isShowBg==nil then
        isShowBg=true
    end
    if gemsCount==nil then
        gemsCount=0
    end
    if gatherCount==nil then
        gatherCount=0
    end
    local resTb={}
    local mineType=tonumber(mineType)
    if mineType==6 then
        do return resTb end
    end
    local level=tonumber(level)
    local richLv=tonumber(richLv)
    local goldMineLv=tonumber(goldMineLv)
    local gatherCount=tonumber(gatherCount)
    local gemsCount=tonumber(gemsCount)
    local key=self:getBaseResKey(mineType)
    local alienOpen=alienTechVoApi:isCanGatherAlienRes()
    local uniformTechOpen=armyUniformTechVoApi:checkSwitchOpen()
    local pos = nil
    if paramTb and paramTb.pos then
        pos = paramTb.pos
    end 

    --全部资源采集速度提升x%：公式=（原时长）/（1+加速比例1+加速比例2+……+加速比例n），最终秒数向上取整--全部资源采集速度提升x%：公式=（原时长）/（1+加速比例1+加速比例2+……+加速比例n），最终秒数向上取整
    local buffNum=G_addBuff("b55") or 0

    --区域战buff
    -- local buffValue=0
    -- if localWarVoApi then
    --     local buffType=5
    --     local buffTab=localWarVoApi:getSelfOffice()
    --     if G_getHasValue(buffTab,buffType)==true then
    --         buffValue=G_getLocalWarBuffValue(buffType)
    --     end
    -- end

    if goldMineLv and tonumber(goldMineLv)>0 then --金矿
        require "luascript/script/config/gameconfig/island"
        local speed=islandCfg[mineType][tonumber(goldMineLv)].resource*goldMineCfg.resOutputCfg.resUp
        if key then
            local name,pic=getItem(key,"u")
            if isShowBg==false then
                pic=self:getBaseResPicName(mineType)
            end
            table.insert(resTb,{type="u",key=key,name=name,pic=pic,speed=speed})
        end
        if goldMineCfg.resOutputCfg.u then
            for k,v in pairs(goldMineCfg.resOutputCfg.u) do
                if k=="gems" then
                    local name,pic=getItem(k,"u")
                    if isShowBg==false then
                        pic="IconGold.png"
                    end
                    table.insert(resTb,{type="u",key=k,name=name,pic=pic,speed=3600/v.time})
                end
            end
        end
        if alienOpen==true and goldMineCfg.resOutputCfg.r then
            for k,v in pairs(goldMineCfg.resOutputCfg.r) do
                local name,pic=getItem(k,"r")
                if isShowBg==false then
                    local id=RemoveFirstChar(k)
                    pic="alien_mines"..id.."_"..id..".png"
                end
                table.insert(resTb,{type="r",key=k,name=name,pic=pic,speed=speed*v.speed,rate=v.speed})
            end
        end
        if uniformTechOpen==true and goldMineCfg.resOutputCfg.uniformTech then
            for k,v in pairs(goldMineCfg.resOutputCfg.uniformTech) do
                local name,pic=getItem(k,"uniformTech")
                table.insert(resTb,{type="uniformTech",key=k,name=name,pic=pic,speed=math.min(speed*v.speed, v.max),rate=v.speed,maxCount=v.max})
            end
        end
    elseif richLv and tonumber(richLv)>0 then --富矿
        require "luascript/script/config/gameconfig/island"
        local speed=islandCfg[mineType][level].resource*self:getRichMineAdd(richLv)
        if key then
            local name,pic=getItem(key,"u")
            if isShowBg==false then
                pic=self:getBaseResPicName(mineType)
            end
            -- speed=math.ceil(speed*(1+buffNum))
            speed=self:getSpeedWithBuff(speed, pos, mineType)
            table.insert(resTb,{type="u",key=key,name=name,pic=pic,speed=speed})
        end
        if alienOpen==true then
            if alienTechCfg.collect[richLv+1] then
                local collectCfg=alienTechCfg.collect[richLv+1]
                local name,pic=getItem(collectCfg.res,"r")
                if isShowBg==false then
                    local id=RemoveFirstChar(collectCfg.res)
                    pic="alien_mines"..id.."_"..id..".png"
                end
                table.insert(resTb,{type="r",key=collectCfg.res,name=name,pic=pic,speed=speed*collectCfg.rate,rate=collectCfg.rate})
            end
        end
        if uniformTechOpen==true then
            for k,v in pairs(uniformTechCfg.resList) do
                local collectCfg=v
                local name,pic=getItem(collectCfg.res,"uniformTech")
                table.insert(resTb,{type="uniformTech",key=collectCfg.res,name=name,pic=pic,speed=math.min(speed*collectCfg.rate, collectCfg.maxNum),rate=collectCfg.rate,maxCount=collectCfg.maxNum})
            end
        end
    elseif mineType==9 then
        local speed = attackVo.speed or 0
        for k,v in pairs(attackVo.res) do
            key = k
        end
        local name,pic,null3,null4,null5,null6,null7,null8,mPic=getItem(key,"ad")
        table.insert(resTb,{type="ad",key=key,name=name,pic=mPic,speed=speed})
        name,pic,null3,null4,null5,null6,null7,null8,mPic=getItem("g1","ad")
        table.insert(resTb,{type="ad",key="g1",name=name,pic=mPic,speed=allianceCity.collectg1})
    else
        require "luascript/script/config/gameconfig/island"
        local speed=islandCfg[mineType][tonumber(level)].resource
        if key then
            local name,pic=getItem(key,"u")
            if isShowBg==false then
                pic=self:getBaseResPicName(mineType)
            end
            -- speed=math.ceil(speed*(1+buffNum))
            speed=self:getSpeedWithBuff(speed, pos, mineType)
            table.insert(resTb,{type="u",key=key,name=name,pic=pic,speed=speed})
        end
        if alienOpen==true then
            collectCfg=alienTechCfg.collect[1]
            local name,pic=getItem(collectCfg.res,"r")
            if isShowBg==false then
                local id=RemoveFirstChar(collectCfg.res)
                pic="alien_mines"..id.."_"..id..".png"
            end
            table.insert(resTb,{type="r",key=collectCfg.res,name=name,pic=pic,speed=speed*collectCfg.rate,rate=collectCfg.rate})
        end
        if uniformTechOpen==true then
            for k,v in pairs(uniformTechCfg.resList) do
                local collectCfg=v
                local name,pic=getItem(collectCfg.res,"uniformTech")
                table.insert(resTb,{type="uniformTech",key=collectCfg.res,name=name,pic=pic,speed=math.min(speed*collectCfg.rate, collectCfg.maxNum),rate=collectCfg.rate,maxCount=collectCfg.maxNum})
            end
        end
    end
    
    return resTb
end

function worldBaseVoApi:setGoldmineFlag(flag)
    self.goldmineFlag=flag
end

function worldBaseVoApi:getGoldmineFlag()
    return self.goldmineFlag
end

--根据地图坐标获取Vo
function worldBaseVoApi:getBaseVoByAreaXY(areaX,areaY)
    if areaX and areaY then
        if self.allBaseByArea[areaX]~=nil and self.allBaseByArea[areaX][areaY]~=nil then
             return self.allBaseByArea[areaX][areaY]
        end
    end
    return nil
end

function worldBaseVoApi:getAreaXY(x,y)
    local ppoint=self:toPiexl(ccp(x,y))
    local areaX=math.ceil(ppoint.x/1000)
    local areaY=math.ceil(ppoint.y/1000)
    if ppoint.x%1000==0 then
        areaX=areaX+1
    end
    if ppoint.y%1000==0 then
        areaY=areaY+1
    end
    return areaX*1000+areaY,x*1000+y
end

--检测扫矿是否合法（不合法时，金矿和富矿都显示成普通矿）
function worldBaseVoApi:checkSaokIllegal()
    local maxSk=9 --检测时间内合法扫矿次数，达到这个次数之后的扫矿的就认定为不合法
    if base.serverTime<=self.sktime then
        self.skcount=self.skcount+1
        if self.skcount>=maxSk then
            self.illegalSaok=true
            -- self.sktime = base.serverTime+60
            -- self.skcount = 0
        end
    end
    print("self.skcount=======",self.skcount)
    print("self.illegalSaok=======",self.illegalSaok)
end

--当前是否是不合法扫矿
function worldBaseVoApi:isIllegalSaok()
    return self.illegalSaok
end

function worldBaseVoApi:setSearchFlag(flag)
    self.searchFlag=flag
    print("self.searchFlag set",self.searchFlag)
end

--是否是输入坐标搜索矿点的操作
function worldBaseVoApi:getSearchFlag()
    print("self.searchFlag get",self.searchFlag)
    return self.searchFlag
end

function worldBaseVoApi:tick()
    local timeSpace=60  --检测的时间间隔
    local maxSk=9 --检测时间内合法扫矿次数，达到这个次数之后的扫矿的就认定为不合法
    if self.sktime==0 then
        self.sktime=base.serverTime+timeSpace
    end
    if base.serverTime>=self.sktime then
        print("+++++++++checkSaokIllegal+++++++++")
        if self.skcount<maxSk then
            self.illegalSaok=false
            print("+++++++++illegalSaok+++++++++",self.illegalSaok)
        end
        self.sktime=base.serverTime+timeSpace
        self.skcount=0
    end
end

---------------------- 军团领地 --------------------

-- 获取军团领地 地块图片名
function worldBaseVoApi:getAllianceBaseFloorName(subType)
    if tonumber(subType)==0 then
        subType = 1
    end
    local name
    if tonumber(subType)~=nil then
        name = subType
    else
        name = RemoveFirstChar(subType)
    end
    return "ad_build_floor_"..name..".png"
end

-- 获取军团领地 建筑图片名
function worldBaseVoApi:getAllianceBaseBuildName(subType,mapId)
    if tonumber(subType)==0 then
        subType = 1
    end
    local name
    if tonumber(subType)~=nil then
        name = subType
    else
        name = RemoveFirstChar(subType)
    end
    -- 先检查自己的mapid，是否损毁，再检查主基地的mapid，是否损毁
    if mapId and (allianceDomainVoApi:getBuildStatusOfWar(mapId)==2 or allianceDomainVoApi:getBuildStatusOfWar(allianceDomainVoApi:getDomainMainBaseMid("b"..name,mapId) or 0)==2) then
        return "ad_build_"..name.."_destroy.png"
    else
        return "ad_build_"..name..".png"
    end
end

-- 检测此区域是否可设置军团领地
-- 0=可以创建 1=中心坐标不是空地 2=有玩家基地 3=有金矿 4=有叛军 5=将领试炼 6=有30级以上的资源矿 7=有资源矿未被军团长占领 8=不可选择边界 9=有其他军团领地 10=入侵军
function worldBaseVoApi:checkSeaCanCreateAllianceDomain(x,y)

    local areaX,areaY = self:getWorldBaseAreaXY(x,y)

    -- 分别查找9种情况

    -- 情况1
    if self.allBaseByArea[areaX*1000+areaY] then
        if self.allBaseByArea[areaX*1000+areaY][x*1000+y]~=nil then
            return 1
        end
    end

    -- 情况8
    if x<=2 or x>=599 or y<=2 or y>=599 then
        return 8
    end
    
    -- 情况9
    for xx=(x-1),(x+1) do
        for yy=(y-1),(y+1) do
            if xx==x and yy==y then
            else
                areaX,areaY = self:getWorldBaseAreaXY(xx,yy)
                if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][xx*1000+yy] then
                    local baseVo = self.allBaseByArea[areaX*1000+areaY][xx*1000+yy]
                    if baseVo then
                        -- 有军团领地
                        if baseVo.type==9 then
                            return 9
                        end
                    end
                end
            end 
        end
    end

    -- 情况2
    for xx=(x-1),(x+1) do
        for yy=(y-1),(y+1) do
            if xx==x and yy==y then
            else
                areaX,areaY = self:getWorldBaseAreaXY(xx,yy)
                if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][xx*1000+yy] then
                    local baseVo = self.allBaseByArea[areaX*1000+areaY][xx*1000+yy]
                    if baseVo then
                        -- 玩家基地
                        if baseVo.type==6 then
                            return 2
                        end
                    end
                end
            end 
        end
    end

    -- 情况3
    for xx=(x-1),(x+1) do
        for yy=(y-1),(y+1) do
            if xx==x and yy==y then
            else
                areaX,areaY = self:getWorldBaseAreaXY(xx,yy)
                if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][xx*1000+yy] then
                    local baseVo = self.allBaseByArea[areaX*1000+areaY][xx*1000+yy]
                    if baseVo then
                        -- 金矿
                        if goldMineVoApi:isGoldMine(baseVo.id)==true then
                            return 3
                        end
                    end
                end
            end 
        end
    end

    -- 情况4
    for xx=(x-1),(x+1) do
        for yy=(y-1),(y+1) do
            if xx==x and yy==y then
            else
                areaX,areaY = self:getWorldBaseAreaXY(xx,yy)
                if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][xx*1000+yy] then
                    local baseVo = self.allBaseByArea[areaX*1000+areaY][xx*1000+yy]
                    if baseVo then
                        -- 叛军
                        if baseVo.type==7 then
                            return 4
                        end
                    end
                end
            end 
        end
    end

    -- 情况5
    for xx=(x-1),(x+1) do
        for yy=(y-1),(y+1) do
            if xx==x and yy==y then
            else
                areaX,areaY = self:getWorldBaseAreaXY(xx,yy)
                if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][xx*1000+yy] then
                    local baseVo = self.allBaseByArea[areaX*1000+areaY][xx*1000+yy]
                    if baseVo then
                        -- 将领试炼
                        if baseVo.type==8 then
                            return 5
                        end
                    end
                end
            end 
        end
    end

    -- 情况6
    for xx=(x-1),(x+1) do
        for yy=(y-1),(y+1) do
            if xx==x and yy==y then
            else
                areaX,areaY = self:getWorldBaseAreaXY(xx,yy)
                if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][xx*1000+yy] then
                    local baseVo = self.allBaseByArea[areaX*1000+areaY][xx*1000+yy]
                    if baseVo then
                        if baseVo.curLv>=allianceCity.mineLimit then
                            return 6 -- 资源矿等级超过30
                        end
                    end
                end
            end 
        end
    end

    -- 自己的出征队列
    local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
    -- 情况7
    for xx=(x-1),(x+1) do
        for yy=(y-1),(y+1) do
            if xx==x and yy==y then
            else
                areaX,areaY = self:getWorldBaseAreaXY(xx,yy)
                if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][xx*1000+yy] then
                    local baseVo = self.allBaseByArea[areaX*1000+areaY][xx*1000+yy]
                    if baseVo then
                        -- 检查资源矿
                        if baseVo.type>=1 and baseVo.type<=5 then
                            if slotTb and SizeOfTable(slotTb)>0 then
                                local isHas = false
                                for k,v in pairs(slotTb) do
                                    local state = attackTankSoltVoApi:getSlotStateAndTime(v)
                                    if (state==2 or state==3) and v.targetid and v.targetid[1]==xx and v.targetid[2]==yy then
                                        isHas = true
                                        do break end
                                    end
                                end
                                if isHas==false then
                                    return 7
                                end
                            else
                                return 7
                            end
                        end
                    end
                end
            end 
        end
    end


    -- 情况10
    for xx=(x-1),(x+1) do
        for yy=(y-1),(y+1) do
            if xx==x and yy==y then
            else
                areaX,areaY = self:getWorldBaseAreaXY(xx,yy)
                if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][xx*1000+yy] then
                    local baseVo = self.allBaseByArea[areaX*1000+areaY][xx*1000+yy]
                    if baseVo then
                        -- 叛军
                        if baseVo.type==100 then
                            return 10
                        end
                    end
                end
            end 
        end
    end

    -- 可以建造
    return 0
end

-- 获取地图四个区域坐标
function worldBaseVoApi:getWorldBaseAreaXY(posX,posY)
    local ppoint=self:toPiexl(ccp(posX,posY))
    local areaX=math.ceil(ppoint.x/1000)
    local areaY=math.ceil(ppoint.y/1000)
    if ppoint.x%1000==0 then
        areaX=areaX+1
    end
    if ppoint.y%1000==0 then
        areaY=areaY+1
    end
    return areaX,areaY
end

-- 判断世界地图大块区域是否有数据
function worldBaseVoApi:checkHasMapData(x,y)
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY]~=nil then
        return true
    else
        return false
    end
end

-- 计算x,y周围八个点炸矿消耗
function worldBaseVoApi:getAllianceDomainDestroyMineCost(x,y)
    local baseVo = nil
    local costSum = 0
    for posY=(y-1),(y+1) do
        for posX=(x-1),(x+1) do
            baseVo = self:getBaseVo(posX,posY)
            if baseVo then
                costSum = costSum + allianceCity.killMine*baseVo.level
            end
        end
    end
    return costSum
end

function worldBaseVoApi:addByBaseVo(x,y,baseVo)
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY]==nil then
        self.allBaseByArea[areaX*1000+areaY]={}
    end
    if self.allBaseByArea[areaX*1000+areaY][x*1000+y]==nil then
        self.allBaseByArea[areaX*1000+areaY][x*1000+y]=baseVo
    else
        self.allBaseByArea[areaX*1000+areaY][x*1000+y].id=nil
        self.allBaseByArea[areaX*1000+areaY][x*1000+y]=baseVo
    end
end

-- 修改保护罩时间
function worldBaseVoApi:updateBaseVoProtectEndTime(x,y,time)
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY]~=nil then
        self.allBaseByArea[areaX*1000+areaY][x*1000+y].ptEndTime=time
    end
    return nil
end


--修改入侵军的信息
function worldBaseVoApi:setBaseInvaderInfo(x,y,data)
    local areaX,areaY = self:getWorldBaseAreaXY(x,y)
    if self.allBaseByArea[areaX*1000+areaY] and self.allBaseByArea[areaX*1000+areaY][x*1000+y] then
        --刷新worldBaseVo中存储的有效数据
        if data.hp then
            self.allBaseByArea[areaX*1000+areaY][x*1000+y].hp = tonumber(data.hp)
        end
        if data.totalhp then
            self.allBaseByArea[areaX*1000+areaY][x*1000+y].maxHp = tonumber(data.totalhp)
        end

        if data.pic then
            local pic1 = tonumber(data.pic)
            if pic1 then
                self.allBaseByArea[areaX*1000+areaY][x*1000+y].pic = pic1 == 0 and 1 or pic1
            end
        end

        if data.bpic and data.bpic ~= "" then
            self.allBaseByArea[areaX*1000+areaY][x*1000+y].bpic = data.bpic
        end

        if data.apic and data.apic ~= "" then
            self.allBaseByArea[areaX*1000+areaY][x*1000+y].apic = data.apic
        end

        if data.grade then
            self.allBaseByArea[areaX*1000+areaY][x*1000+y].level = data.grade
        end
    end
end

function worldBaseVoApi:showWorldBaseSD(layerNum,islandType,param)
    require "luascript/script/game/scene/gamedialog/worldBaseSmallDialog"
    require "luascript/script/game/scene/gamedialog/worldBaseSmallDialognew"
    local island = worldBaseVoApi:getBaseVo(param.x,param.y)
    local function callBack()
        if island then
            if islandType == 3 then
                local sd = worldBaseSmallDialognew:new(islandType,island)
                return sd:init(layerNum)
            else
                local sd = worldBaseSmallDialog:new(islandType,island)
                return sd:init(layerNum)
            end
        end
    end
    if island and island.type==6 then
        armyUniformVoApi:requestUserArmyUniformData(callBack, island.oid)
    else
        callBack()
    end
end

function worldBaseVoApi:showAttackDialog(layerNum,tType,landVo,rebelType,seaWarFlag,params)
    require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
    local td=tankAttackDialog:new(tType,landVo,layerNum,rebelType,seaWarFlag,params)
    local tbArr={getlocal("AEFFighting"),getlocal("dispatchCard"),getlocal("repair")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("AEFFighting"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

---------------------------------------------------

--以下是测试数据，不连后台测试使用
--[[
worldBaseVoApi:add(1,"金属资源点",1,23,3,4)
worldBaseVoApi:add(2,"石油资源点",2,23,2,2)
worldBaseVoApi:add(3,"硅矿资源点",3,23,2,3)
worldBaseVoApi:add(4,"铀矿资源点",4,23,3,3)
worldBaseVoApi:add(5,"金币资源点",5,23,3,1)
worldBaseVoApi:add(67,"本机用户",0,23,1,1)
]]