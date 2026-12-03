-- 幻海争锋地图，每个格子的数据vo
acHhzfMapDataVo={}
function acHhzfMapDataVo:new(infoTb, buildingLayer, layerNum, cellLayer, showDropResPanel)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.buildingLayer = buildingLayer
    nc.cellW = acHhzfFightVoApi.cellW
    nc.cellH = acHhzfFightVoApi.cellH
    nc.layerNum = layerNum
    nc.cellLayer = cellLayer
    nc.showDropResPanel = showDropResPanel
    nc:updateUI(infoTb)
    return nc
end

function acHhzfMapDataVo:dispose()
    local nameBkg = tolua.cast(self.buildingLayer:getChildByTag(self.tagKey+101),"CCSprite")
    if nameBkg then
        nameBkg:removeFromParentAndCleanup(true)
        nameBkg=nil
    end
    local lvLb=tolua.cast(self.buildingLayer:getChildByTag(self.tagKey+102),"CCLabelTTF")
    if lvLb then
        lvLb:removeFromParentAndCleanup(true)
        lvLb=nil
    end
    local nameLb=tolua.cast(self.buildingLayer:getChildByTag(self.tagKey+103),"CCLabelTTF")
    if nameLb then
        nameLb:removeFromParentAndCleanup(true)
        nameLb=nil
    end
    if self.baseSp then
        self.baseSp:stopAllActions()
        self.baseSp:removeFromParentAndCleanup(true)
        self.baseSp = nil
    end
    self = nil
end

function acHhzfMapDataVo:getData(infoTb)
    local info = {
        voId = infoTb[1], --地图唯一的id
        x = tonumber(infoTb[2]),
        y = tonumber(infoTb[3]),
        type = tonumber(infoTb[4]), --地图类型 主基地是100
        level = tonumber(infoTb[5]), --玩家等级
        oid = tonumber(infoTb[7]), --玩家uid
        name = infoTb[8], --玩家名字
        power = infoTb[9], --战力
        protect = tonumber(infoTb[10]), --特殊矿过期时间
        rank = infoTb[11], --军衔 
        pic = infoTb[12], --头像
        alliance = infoTb[13], --军团名字
        troopsTb = infoTb[14], --矿点守军
        rob = tonumber(infoTb[15]), --被采集资源
        skinId = infoTb[16], --基地皮肤
        apic = infoTb[17], ----头像框
        bpic = infoTb[18], --挂件
        basewall = infoTb[19], --基地围墙
        dropRes = infoTb[20], --是否有掉落资源
    }
    self.tagKey = info.x*1000000+info.y*1000
    return info
end

function acHhzfMapDataVo:updateUI2(info)
    print("推送更新地块...")
    if info.protect then
        self.info.protect  = info.protect
    end
    if info.name then
        self.info.name  = info.name
    end
    if info.data and info.data.dres then
        self.info.dropRes  = info.data.dres
    end
    if info.data and info.data.rob then
        self.info.rob  = info.data.rob
    end
    if info.oid then
        self.info.oid  = info.oid
    end
    if info.data and info.data.fleet then
        self.info.troopsTb = info.data.fleet
    end
    self:updateUI(nil, self.info)
end

function acHhzfMapDataVo:updateUI(infoTb, info)
    local info = infoTb and self:getData(infoTb) or info
    if self.info and info.type==1 and self.info.type ==1 then --野怪
        -- 同一野怪，不用刷新
    elseif self.info and (info.type==2 and self.info.type ==2 or info.type==3 and self.info.type ==3) then --矿井
        local icon1 = tolua.cast(self.baseSp:getChildByTag(2001),"CCSprite")
        if icon1 then
            icon1:removeFromParentAndCleanup(true)
            icon1=nil
        end
        local icon2 = tolua.cast(self.baseSp:getChildByTag(2002),"CCSprite")
        if icon2 then
            icon2:removeFromParentAndCleanup(true)
            icon2=nil
        end
        local protectSp = tolua.cast(self.baseSp:getChildByTag(2003),"CCSprite")
        local stateIcon1 = nil

        local bw = G_getW(self.baseSp)
        local bh = G_getH(self.baseSp)
        local iconY = 100

        if info.oid>0 then
            if info.oid == playerVoApi:getUid() then
                stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_zl.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
            else
                stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_fight.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
            end
        elseif info.oid==-1 then --没有守军
            stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_noTroops.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
        end
        if SizeOfTable(info.dropRes)>0 then
            if stateIcon1 then
                stateIcon1:setPositionX(bw*0.5-28)
                G_addSp(self.baseSp, ccp(bw*0.5+28, iconY), "ac_hhzf_fight_icon_state_sq.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2002})
            else
                G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_sq.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2002})
            end
        end
        if protectSp==nil and info.protect>0 and info.type==2 then --只有固定矿类型2，可以被技能施加保护罩，其他不能
            G_addSp(self.baseSp, G_getC(self.baseSp), "ac_hhzf_map_protect.png", {anchorCcp=ccp(0.5,0.5), childNum=2, tag=2003})
        elseif protectSp and info.protect==0 and info.type~=3 then
            protectSp:removeFromParentAndCleanup(true)
            protectSp = nil
        end
    elseif self.info and info.type==4 and self.info.type==4 then --中心建筑
        -- 中心建筑，不用刷新
    elseif self.info and info.type==100 and self.info.type==100 and info.oid == self.oid then
        -- 同一玩家，不用刷新
    else
        if self.info then
            self:dispose()
        end
        self:initBase(info)

        -- test
        -- G_addLb(self.buildingLayer, ccp(info.x*self.cellW-self.cellW*0.5, info.y*self.cellH-self.cellH*0.5), info.x.."-"..info.y, 22, {anchorCcp=ccp(0.5, 0.5)})
    end
    self.info = info
end

-- 获取基地皮肤图片的名称
function acHhzfMapDataVo:getBasePic(info)
    local type = info.type
    if type==1 then --野怪
        return "ac_hhzf_map_build1_lv"..info.level..".png"
    elseif type==2 then --矿井
        return "ac_hhzf_map_build2_lv"..info.level..".png"
    elseif type==3 then --保护矿井
        return "ac_hhzf_map_build2_lv"..info.level..".png"
    elseif type==4 then --中心建筑
        return nil
    elseif type==5 then --限时矿井
        return "ac_hhzf_map_build5.png"
    elseif type==100 then --玩家基地
        -- 判断军衔皮肤开关
        if base.baseSkinSwitch==1 then
            -- 军衔皮肤
            require "luascript/script/config/gameconfig/rankCfg"
            local rankLv = info.rank
            local cfg = rankCfg.rank[rankLv]
            if cfg then
                if cfg.skinId then
                    picName = "world_island_"..type.."_"..cfg.skinId..".png"
                end
            end
        end
        -- 道具皮肤
        if info.skinId>0 then
            if baseSkinCfg[info.skinId] then
                return baseSkinCfg[info.skinId].pic,baseSkinCfg[info.skinId].id
            end
        end
        return "world_island_6.png"
    end
end

function acHhzfMapDataVo:setBaseSpPos(xIdx, yIdx)
    if self.baseSp then
        local pos = ccp(xIdx*self.cellW-self.cellW*0.5, yIdx*self.cellH-self.cellH*0.5)
        self.baseSp:setPosition(pos)
    end
end

-- function acHhzfMapDataVo:baseMove()
--     local pos = ccp(self.info.x*self.cellW-self.cellW*0.5, self.info.y*self.cellH-self.cellH*0.5)
--     if self.baseSp then
--         self.baseSp:setPosition(pos)
--     end
-- end

function acHhzfMapDataVo:initBase(info)
    if info.type==4 then --中心建筑
        -- 如果是王城，不用处理显示，默认主地图加载了
        return
    end
    local skinId = info.skinId
    local picName = self:getBasePic(info)
    local pos = ccp(info.x*self.cellW-self.cellW*0.5, info.y*self.cellH-self.cellH*0.5)
    local iconY = 100

    if info.type==1 then --野怪
        self.baseSp = G_addSp(self.cellLayer, pos, picName, {anchorCcp=ccp(0.5,0.5), childNum=10, noTouch=true})
        G_addSp(self.baseSp, G_getC(self.baseSp), "ac_hhzf_map_wather_m"..info.level..".png", {anchorCcp=ccp(0.5,0.5), childNum=-1})
    elseif info.type==2 or info.type==3 then --矿井
        self.baseSp = G_addSp(self.cellLayer, pos, picName, {anchorCcp=ccp(0.5,0.5), childNum=10, noTouch=true})
        G_addSp(self.baseSp, ccp(G_getW(self.baseSp)*0.5,G_getH(self.baseSp)*0.5-24), "ac_hhzf_map_wather_m0.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, scale=0.58})
        local playTb = {1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
        G_addOneEff(self.baseSp, G_getC(self.baseSp), 20, "ac_hhzf_map_build2_eff", {delay = 0.1, isblend=false, playTb=playTb})
        local bw = G_getW(self.baseSp)
        local bh = G_getH(self.baseSp)
        local stateIcon1 = nil
        if info.oid>0 then
            if info.oid == playerVoApi:getUid() then
                stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_zl.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
            else
                stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_fight.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
            end
        elseif info.oid==-1 then --没有守军
            stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_noTroops.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
        end
        -- 有掉落资源
        if SizeOfTable(info.dropRes)>0 then
            if stateIcon1 then
                stateIcon1:setPositionX(bw*0.5-28)
                G_addSp(self.baseSp, ccp(bw*0.5+28, iconY), "ac_hhzf_fight_icon_state_sq.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2002})
            else
                G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_sq.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
            end
        end
        if info.type==3 or info.protect>0 then --保护矿井
            G_addSp(self.baseSp, G_getC(self.baseSp), "ac_hhzf_map_protect.png", {anchorCcp=ccp(0.5,0.5), childNum=2, tag=2003})
        end
    elseif info.type==5 then --限时矿井
        self.baseSp = G_addSp(self.cellLayer, pos, picName, {anchorCcp=ccp(0.5,0.5), childNum=10, noTouch=true})
        G_addSp(self.baseSp, ccp(G_getW(self.baseSp)*0.5-2,G_getH(self.baseSp)*0.5-22), "ac_hhzf_map_wather_m0.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, scale=0.65})
        local playTb = {1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
        G_addOneEff(self.baseSp, G_getC(self.baseSp), 20, "ac_hhzf_map_build5_eff", {delay = 0.1, isblend=false, playTb=playTb})

        local bw = G_getW(self.baseSp)
        local bh = G_getH(self.baseSp)
        local stateIcon1 = nil
        if info.oid>0 then
            if info.oid == playerVoApi:getUid() then
                stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_zl.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
            else
                stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_fight.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
            end
        else --没有守军
            stateIcon1 = G_addSp(self.baseSp, ccp(bw*0.5, iconY), "ac_hhzf_fight_icon_state_noTroops.png", {anchorCcp=ccp(0.5,0.5), childNum=10, tag=2001})
        end
    elseif info.type == 100 then
        local baseSp = G_addSp(self.buildingLayer, pos, picName, {anchorCcp=ccp(0.5,0.5), childNum=100-info.y, noTouch=true})
        self.baseSp = baseSp
        if base.baseSkinSwitch == 1 then
            if skinId and skinId == 24 then
                baseSp:setScale(0.8)
            elseif skinId and skinId == 69 then
                baseSp:setScale(0.7)
            else
                baseSp:setScale(0.85)
            end
        else
            if skinId and skinId == 24 then
                baseSp:setScale(0.75)
            else
                baseSp:setScale(0.8)
            end
        end
        if skinId== 25 then
            G_getMainBuildAddSkin(skinId, baseSp ,nil, baseSp:getContentSize().width*0.5-70,baseSp:getContentSize().height*0.5-60)
        elseif skinId== 97 then
            G_getMainBuildAddSkin(skinId, baseSp,nil,baseSp:getContentSize().width*0.5,baseSp:getContentSize().height*0.5,nil,true)
        elseif skinId== 98 then
            G_getMainBuildAddSkin(skinId, baseSp,nil,baseSp:getContentSize().width*0.5 + 12,baseSp:getContentSize().height*0.5 - 20,nil,true)
        elseif skinId== 53 or skinId == 72 or skinId== 73 or skinId== 74 or skinId== 77 or skinId== 80 or skinId== 81 or skinId== 82 or skinId== 86 or skinId== 88 or skinId>= 90 then 
            G_getMainBuildAddSkin(skinId, baseSp,nil,nil,nil,nil,true)
        elseif skinId== 87 then
            G_getMainBuildAddSkin(skinId, baseSp,nil,nil,baseSp:getContentSize().height*0.8,0.75,true)
        elseif skinId== 89 then
            local skinSp=G_getMainBuildAddSkin(skinId, baseSp,nil,nil,nil,nil,true)
            skinSp:setScale(0.65)
        elseif skinId== 91 then
            G_getMainBuildAddSkin(skinId, baseSp,nil,baseSp:getContentSize().width*0.65,baseSp:getContentSize().height*0.8,nil,true)
        else
            G_getMainBuildAddSkin(skinId, baseSp)
        end
        if info.basewall and info.basewall~=0 then
            local showScaleCfg = {w7=0.75, w12=0.65}
            local showScale = showScaleCfg["w"..info.basewall]
            G_getMainBuildAddWall(info.basewall, baseSp, {scale1 = showScale,isWorld = true})
        end

        local nameBkg = G_addSp(baseSp, ccp(G_getW(baseSp)*0.5, 0), "ac_hhzf_fight_nameBkg.png", {anchorCcp=ccp(0.5,0), childNum=10, tag=self.tagKey+101})
        local lv = G_addLb(nameBkg, ccp(23, G_getH(nameBkg)*0.5), info.level, 18, {anchorCcp=ccp(0.5, 0.5), childNum=11, tag=self.tagKey+102})
        local nameStr = info.type==100 and info.name or getlocal("ac_hhzf_map_islane_"..info.type)
        local name = G_addWrapLb(nameBkg, ccp(30, G_getH(nameBkg)*0.5), nameStr, G_getLS(20,18), 135, {anchorCcp=ccp(0, 0.5), lbType="center", childNum=12, tag=self.tagKey+103})


        -- local lb = GetTTFLabel((info.name == "" and "****" or info.name), 24)
        -- lb:setAnchorPoint(ccp(0.5, 0.5))
        -- if info.allianceName ~= playerVoApi:getPlayerAname() and allianceDomainVoApi:checkOtherAllianceSignUp(info.allianceName) == true then
        --     lb:setColor(G_ColorRed)
        -- end
        -- local function userNameClick()
        -- end
        
        -- local userNameSp = LuaCCScale9Sprite:createWithSpriteFrameName("world_scene_play_name_bkg.png", CCRect(80, 10, 1, 1), userNameClick)
        -- -- userNameSp:setOpacity(200)
        -- local nameSpW = math.max(G_getW(userNameSp), lb:getContentSize().width + 66)
        -- userNameSp:setAnchorPoint(ccp(0.5, 0))
        -- userNameSp:setPosition(ccp(baseSp:getContentSize().width / 2, 18))--baseSp:getContentSize().height-12
        -- baseSp:addChild(userNameSp, 2)
        -- userNameSp:setContentSize(CCSizeMake(nameSpW, 44))
        -- userNameSp:addChild(lb)
        -- userNameSp:setTouchPriority(10)
        -- lb:setTag(1001)
        -- lb:setPosition(ccp(nameSpW*0.5+18, G_getH(userNameSp)*0.5))
        -- userNameSp:setTag(100)
        -- userNameSp:setVisible(self.showInfo)
        -- if userNameSp.setCascadeColorEnabled then
        --     userNameSp:setCascadeColorEnabled(true)
        -- end

        -- G_addLb(userNameSp, ccp(26, G_getH(userNameSp)*0.5), info.level, 18, {anchorCcp=ccp(0.5,0.5), tag=1002})
        
       
        -- local allianceSp, allianceIcon = nil, nil
        -- local allianceSpPosX, allianceSpPosY = userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, userNameSp:getPositionY() + userNameSp:getContentSize().height / 2 - 4
        -- if allianceVoApi:getSelfAlliance() ~= nil and info.allianceName == allianceVoApi:getSelfAlliance().name then
        --     if(base.allianceFlagSwitch == 1)then
                
        --         allianceSp, allianceIcon = allianceFlagVoApi:getCurFlagAndIcon()
        --         local allianceSpBefore = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
        --         allianceSp:setScale(allianceSpBefore:getContentSize().width / allianceSp:getContentSize().width)
        --         allianceSp:setAnchorPoint(ccp(1, 0.5))
        --         allianceSp:setPosition(ccp(allianceSpPosX, allianceSpPosY))
                
        --         allianceIcon:setAnchorPoint(ccp(0.5, 0.5))
        --         allianceIcon:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height / 2 + 15)
        --         allianceSp:addChild(allianceIcon, 1)
                
        --         local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
        --         pole:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height + 12)
        --         pole:setAnchorPoint(ccp(0.5, 1))
        --         allianceSp:addChild(pole, -1)
                
        --         baseSp:addChild(allianceSp, 2)
        --         allianceSp:setTag(103)
        --     else
        --         allianceSp = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
        --         allianceSp:setAnchorPoint(ccp(1, 0.5))
        --         allianceSp:setPosition(ccp(userNameSp:getPositionX() - userNameSp:getContentSize().width / 2, userNameSp:getPositionY() + userNameSp:getContentSize().height / 2))
        --         baseSp:addChild(allianceSp)
        --         allianceSp:setTag(103)
        --     end
            
        -- elseif base.allianceFlagSwitch == 1 and info.allianceName and tostring(info.allianceName) ~= "0" and tostring(info.allianceName) ~= "" and info.allianceName ~= getlocal("alliance_info_content") then
        --     -- if vv.allianceFlag ~= nil and SizeOfTable(vv.allianceFlag) == SizeOfTable(allianceFlagCfg.list) then
        --     --     allianceSp, allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(vv.allianceFlag[1], vv.allianceFlag[2], vv.allianceFlag[3], vv.allianceFlag[4])
        --     -- else
        --         local flagTb = allianceFlagVoApi:getDefaultFlag(info.allianceName or "")
        --         allianceSp, allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(flagTb[1], flagTb[2], flagTb[3], flagTb[4])
        --     -- end
        --     local allianceSpBefore = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
        --     allianceSp:setScale(allianceSpBefore:getContentSize().width / allianceSp:getContentSize().width)
        --     allianceSp:setAnchorPoint(ccp(1, 0.5))
        --     allianceSp:setPosition(ccp(allianceSpPosX, allianceSpPosY))
        --     allianceIcon:setAnchorPoint(ccp(0.5, 0.5))
        --     allianceIcon:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height / 2 + 15)
        --     allianceSp:addChild(allianceIcon, 1)
        --     local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
        --     pole:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height + 12)
        --     pole:setAnchorPoint(ccp(0.5, 1))
        --     allianceSp:addChild(pole, -1)
        --     baseSp:addChild(allianceSp, 2)
        --     allianceSp:setTag(103)
        -- end
        -- local isShow = true
        -- if self.showInfo ~= nil then
        --     isShow = self.showInfo
        -- end
        -- if allianceSp then
        --     allianceSp:setVisible(isShow)
        -- end
    end

    if info.type < 6 then
        local nameBkg = G_addSp(self.buildingLayer, ccp(pos.x, pos.y-self.cellH*0.5), "ac_hhzf_fight_nameBkg.png", {anchorCcp=ccp(0.5,0), childNum=10, tag=self.tagKey+101})
        local nx = G_getPx(nameBkg)-G_getW(nameBkg)*0.5
        local ny = G_getPy(nameBkg)+G_getH(nameBkg)*0.5
        local lv = G_addLb(self.buildingLayer, ccp(nx+23, ny), info.level, 22, {anchorCcp=ccp(0.5, 0.5), childNum=11, tag=self.tagKey+102})
        local nameStr = info.type==100 and info.name or getlocal("ac_hhzf_map_islane_"..info.type)
        local name = G_addWrapLb(self.buildingLayer, ccp(nx+30, ny), nameStr, G_getLS(20,18), 135, {anchorCcp=ccp(0, 0.5), lbType="center", childNum=12, tag=self.tagKey+103})
    end
end

function acHhzfMapDataVo:showBuildingInfoSd_type2_3()
    local function showFun(detailInfo)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapBuildingInfoSd2"
        local sDialog = acHhzfMapBuildingInfoSd2:new()
        sDialog:init(self.layerNum, self.info, nil, detailInfo)
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            acHhzfVoApi:updateSpecialData(sData.data)
            detailInfo = sData.data and sData.data.sdata or {}
            showFun(detailInfo)
        end
    end
    -- 如果有玩家占领，需要先请求玩家名字，采集信息
    if self.info.oid>0 then
        socketHelper2:seawarserver_scout(requestCallBack, {self.info.x, self.info.y})
    else
        showFun()
    end
end

function acHhzfMapDataVo:showBuildingDropResSd_type2_3()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapBuildingInfoSd2"
    local sDialog = acHhzfMapBuildingInfoSd2:new()
    sDialog:init(self.layerNum, self.info, true)
end

function acHhzfMapDataVo:clkFun()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local type = self.info.type
    if type<6 then --野怪
        -- if type==4 then
        --     -- 王城未到开启时间
        --     if base.serverTime<vo.ast+cfg.bulidUnlockTime then
        --         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_map_fight_wc_unlock"),30)
        --         do return end
        --     end
        -- end
        if (type==2 or type==3) and SizeOfTable(self.info.dropRes)>0 then
            -- 如果矿有掉落资源
            self.showDropResPanel(self)
            do return end
        end
        self:showBuildingInfoSd_type2_3()
        
    -- elseif type==2 then --矿井
    --     require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapBuildingInfoSd2"
    --     local sDialog = acHhzfMapBuildingInfoSd2:new()
    --     sDialog:init(self.layerNum+1, self.info)
    -- elseif type==3 then --保护矿井
    --     require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapBuildingInfoSd2"
    --     local sDialog = acHhzfMapBuildingInfoSd2:new()
    --     sDialog:init(self.layerNum+1, self.info)
    -- elseif type==4 then --中心建筑
    --     require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapBuildingInfoSd2"
    --     local sDialog = acHhzfMapBuildingInfoSd2:new()
    --     sDialog:init(self.layerNum+1, self.info)
    -- elseif type==5 then --限时矿井
    --     require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapBuildingInfoSd2"
    --     local sDialog = acHhzfMapBuildingInfoSd2:new()
    --     sDialog:init(self.layerNum+1, self.info)
    elseif type==100 then --玩家基地
        local function callFun(suitData)
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapBuildingInfoSd"
            local sDialog = acHhzfMapBuildingInfoSd:new()
            sDialog:init(self.layerNum, self.info, suitData)
        end

        if self.info.oid == playerVoApi:getUid() then --玩家自己
            local vo = acHhzfVoApi:getAcVo()
            local suitData = {}
            suitData.userCard = vo.card
            suitData.imageId = vo.imid
            suitData.medal = vo.medal
            suitData.suit = vo.suit
            suitData.arinfo = vo.arinfo
            callFun(suitData)
        else
            local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData2(data)
            local aum = sData.data and sData.data.aum
            if ret==true and aum then
                    local suitData = {}
                    suitData.userCard = aum.card
                    suitData.imageId = aum.imid
                    suitData.medal = aum.medal
                    suitData.suit = aum.suit
                    suitData.arinfo = aum.arinfo
                    callFun(suitData)
                end
            end
            socketHelper2:seawarserver_getaum(realSwitchSubTab, self.info.oid) 
        end
    end
end


