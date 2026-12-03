--基地围墙管理类
baseWallVoApi={
    require "luascript/script/config/gameconfig/baseWallCfg",
    require "luascript/script/config/gameconfig/baseWallPosCfg",
}
--每次重新打开战力引导页面时下面的数据要刷新
function baseWallVoApi:clear()
    self.initFlag = false
    self.ownWallIdTb = nil
    self.useWallId = nil
end
--获取围墙列表
function baseWallVoApi:getShowWallIndexTb()
    local WallTb = {0} --0是默认
    if baseWallCfg.main then
        for i=1,SizeOfTable(baseWallCfg.main) do
            if G_isZhCNorZhTW() == false and (baseWallCfg.main[i].areaShow == 0 or baseWallCfg.main[i].areaShow == 2) then
                table.insert(WallTb,2,i)
            elseif  G_isZhCNorZhTW() == true and (baseWallCfg.main[i].areaShow == 0 or baseWallCfg.main[i].areaShow == 1) then
                table.insert(WallTb,2,i)
            end
        end
    end
    return WallTb
end

function baseWallVoApi:getBuffValueByKey(buffName)
    local buffValue = 0
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll[buffName] then
        buffValue = spAttUpAll[buffName]
    end
    return buffValue
end


function baseWallVoApi:getTroopsAdd()
    local troopsAdd = 0
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.add then
        troopsAdd = spAttUpAll.add
    end
    return troopsAdd
end

function baseWallVoApi:getTotalBaseAtt(tankType)
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    local useAtt,useShipType = self:getUseWallAtt()
    if useAtt then
        local useActive = true
        if useShipType then
            useActive = false
            for k,v in pairs(useShipType) do
                if v == tonumber(tankType) then
                    useActive = true
                    break
                end
            end
        end
        for k,v in pairs(useAtt) do
            if attUpForAll[k] then
                attUpForAll[k] = attUpForAll[k] + v
            else
                attUpForAll[k] = v
            end
        end
    end
    return attUpForAll
end

function baseWallVoApi:getUseWallAtt()
    if self.useWallId then
        local skinCfg = self:getWallCfgById(self.useWallId)
        local statusCd = self:getWallDataById(self.useWallId)
        if skinCfg and statusCd then
            if statusCd == 0 or (statusCd > 0 and skinCfg.useAttExist and skinCfg.useAttExist == 1) then
                return skinCfg.attUp1, skinCfg.shipType1
            end
        end
    end
    return nil
end

function baseWallVoApi:getUseWallId()
    if self.useWallId and self.useWallId > 0 then
        local statusCd = self:getWallDataById(self.useWallId)
        if statusCd == 0 or (statusCd > 0 and base.serverTime <= statusCd) then
            return self.useWallId,statusCd
        end
    end
    return 0,0
end

--获取围墙数据
function baseWallVoApi:getBaseWallData(callback)
    if base.baseWallSwitch == 0 then--开完未开
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("funcWillOpen"),30)
        do return end
    end

    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.basewall then
                self:initData(sData.data.basewall,true)
                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:baseWallInitRequest(onRequestEnd)
end

--初始化皮肤数据
function baseWallVoApi:initData(wallData,isInit)
    local perUseWallId = self.useWallId
    if wallData then
        if wallData.walls then
            self.ownWallIdTb = wallData.walls
        end
        if wallData.wall then
            self.useWallId = wallData.wall
        end

        -- if isInit ~= true and self.useWallId ~= perUseWallId then
        --     local events={}
        --     local statusCd = baseWallVoApi:getWallDataById(self.useWallId)
        --     if statusCd > 0 then
        --         events["base_Wall_0"] = {type=1}--使用限时皮肤
        --     else
        --         events["base_Wall_1"] = {type=1}--使用永久皮肤
        --     end
        --     statisticsHelper:behaviorEvents(events)
        -- end

        self.initFlag = true
    end
end

function baseWallVoApi:getWallCfgById(wallid)
    wallid = tonumber(wallid)
    if baseWallCfg.main[wallid] then
        return baseWallCfg.main[wallid]
    end
    return nil
end

function baseWallVoApi:getWallPosCfgById(wallid)
    wallid = tonumber(wallid)
    if baseWallPosCfg[wallid] then
        return baseWallPosCfg[wallid]
    end
    return nil
end

local function isCompleteWallSkinComboCfg(cfg)
    return cfg
        and type(cfg.scale1) == "number"
        and cfg.scale1 >= 0.1
        and type(cfg.scale2) == "number"
        and cfg.scale2 >= 0.1
        and type(cfg.x1) == "number"
        and type(cfg.y1) == "number"
        and type(cfg.x2) == "number"
        and type(cfg.y2) == "number"
end

function baseWallVoApi:getWallSkinComboCfg(skinId,wallId)
    skinId = tonumber(skinId) or 0
    wallId = tonumber(wallId)
    if wallId and baseWallPosCfg and baseWallPosCfg.skinCombo
        and baseWallPosCfg.skinCombo[skinId] then
        local comboCfg = baseWallPosCfg.skinCombo[skinId][wallId]
        -- 正式预览配置补丁没有安装时保持旧 getter 行为，避免配置被拦截后无人应用。
        local previewPatchActive = baseWallDialog
            and baseWallDialog.__wallPreviewCfgPatched == true
        if previewPatchActive ~= true then
            return comboCfg
        end
        -- 完整配置进入创建链，让延迟特效直接取得最终值。
        -- wall4/wall10 的附加节点不读取创建参数，需保留原始基线后由正式预览补丁整体换算。
        if isCompleteWallSkinComboCfg(comboCfg) and wallId ~= 4 and wallId ~= 10 then
            return comboCfg
        end
    end
    return nil
end


function baseWallVoApi:getWallPicByCfgId(wallid)
    wallid = tonumber(wallid)
    if baseWallCfg.main[wallid] then
        return baseWallCfg.main[wallid].pic,baseWallCfg.main[wallid].id
    end
    return nil
end

function baseWallVoApi:getWallDayCfg(wallId,dayIndex)
    if wallId and dayIndex and wallId > 0 and dayIndex > 0 then
        local wallCfg = self:getWallCfgById(wallId)
        if wallCfg and wallCfg.days and dayIndex <= SizeOfTable(wallCfg.days) then
            return wallCfg.days[dayIndex]
        end
    end
    return nil
end

--获得某皮肤的使用属性
-- 使用属性包含shipType1、attUp1两个字段，当当前皮肤生效（永久型的被选中，或限时皮肤生效且useAttExist=1），则相应shipType1的船类型（如果没有shipType1字段则表示对所有舰船生效）战斗时将增加attUp1相应的属性。
function baseWallVoApi:getUseAtt(wallId,day)
    if wallId and day then
        local wallCfg = self:getWallCfgById(wallId)
        if wallCfg then
            if day == 0 or (day > 0 and wallCfg.useAttExist and wallCfg.useAttExist == 1) then
                return wallCfg.attUp1, wallCfg.shipType1,wallCfg.spAttUp1
            end
        end
    end
    return nil
end

--获得某皮肤的拥有属性
-- 拥有属性包含shipType2、attUp2、spAttUp三个字段，
-- 当玩家获得永久皮肤时即生效，
-- 对于shipType2的船类型（如果没有shipType2字段则表示对所有舰船生效）直接加上相应的attUp2相应的属性（注意与使用属性的区别，这个是类似养成线一样累加加上。）另外如果有spAttUp则相应增加数值。
function baseWallVoApi:getOwnAtt(wallId,day)
    if wallId and day and day == 0 then
        local wallCfg = self:getWallCfgById(wallId)
        if wallCfg then
            return wallCfg.attUp2, wallCfg.shipType2, wallCfg.spAttUp2
        end
    end
    return nil
end



--根据皮肤id获得该皮肤相关数据>0(过期时间),0(永久)
function baseWallVoApi:getWallDataById(wallId)
    if wallId == 0 then
        return 0
    end
    if wallId and self.ownWallIdTb then
        return self.ownWallIdTb[tostring(wallId)]
    end
    return nil
end


function baseWallVoApi:getTotalAtt()
    local attUpForAll = {}
    local spAttUpAll = {}
    if self.ownWallIdTb then
        for k,v in pairs(self.ownWallIdTb) do
            if v and v == 0 then
                local skinCfg = self:getWallCfgById(k)
                if skinCfg then
                    if skinCfg.attUp2 then
                        for k2,v2 in pairs(skinCfg.attUp2) do
                            if attUpForAll[k2] == nil then
                                attUpForAll[k2] = v2
                            else
                                attUpForAll[k2] = attUpForAll[k2] + v2
                            end
                        end
                    end

                    if skinCfg.spAttUp2 then
                        for k2,v2 in pairs(skinCfg.spAttUp2) do
                            if spAttUpAll[k2] == nil then
                                spAttUpAll[k2] = v2
                            else
                                spAttUpAll[k2] = spAttUpAll[k2] + v2
                            end
                        end
                    end
                end
            end
        end
    end
    return attUpForAll,spAttUpAll
end

--使用道具获得新围墙
function baseWallVoApi:changeWallByUseProp(wallId,propId,callback,layerNum)
    if wallId and propId then
        local propNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId))) or 0
        if propNum <= 0 then--道具不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),30)
            do return end
        end
        -- 使用皮肤类道具
        if propCfg[propId].useGetBasewall == nil then
            do return end
        end

        -- 准备使用的装扮id
        local useWallId = propCfg[propId].useGetBasewall.id
        local nowWallId = self:getUseWallId()
        local refreshWall = false
        if useWallId~=nowWallId then
            refreshWall = true
        else
            -- -- 如果当前开关打开，显示基地装扮
            -- if worldBaseVoApi:getShowSkinFlag()==true then
            --     refreshWall = false
            -- else
            --     refreshWall = true
            -- end
            refreshWall = true
        end


        local function usePropsCallback()
            local function callbackUseProc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    --统计使用物品
                    statisticsHelper:useItem(propId,1)
                    local str = getlocal("use_prop_success",{getlocal(propCfg[propId].name)})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                    if sData and sData.data then
                        if sData.data.reward then
                            local reward=FormatItem(sData.data.reward,false)
                            G_showRewardTip(reward)
                        end
                        if sData.data.basewall then
                            self:initData(sData.data.basewall)
                        end
                    end
                    if callback then
                        callback()
                    end
                    -- local state,taskCfg,step = chapterTaskVoApi:getGuideState()
                    -- if state == "end" then
                    --     chapterTaskVoApi:stopCurStep()
                    --     G_closeAllCommonDialog()
                    --     chapterTaskGuide:toNextStep({index=4,havePanel=true},"chapterTask",curStep,curIdx)
                    -- end

                    -- 需要刷新自己在直接的基地外观
                    if refreshWall == true then
                        -- 如果玩家游戏设置里面装扮的开关是关闭的，则需要提示玩家
                        -- if worldBaseVoApi:getShowSkinFlag()~=true then
                        --     local function setShowSkinSetting( ... )
                        --         -- 先复位按钮状态，等数据返回成功之后再设置按钮状态
                        --         local function gameSettingsCallback(fn,data)
                        --             if base:checkServerData(data)==true then
                        --                 CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showBaseSkin,2)
                        --                 CCUserDefault:sharedUserDefault():flush()
                        --                 worldBaseVoApi:showBaseSkin(true)
                        --             end
                        --         end
                        --         local sid="s"..5
                        --         local autoSwitch=1
                        --         socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
                        --     end
                        --     smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),setShowSkinSetting,getlocal("dialog_title_prompt"),getlocal("player_skin_switch_prompt"),nil,layerNum+1,nil,nil,nil,getlocal("open_setting"))
                        -- else
                            -- 刷新世界地图上的建筑
                            worldBaseVoApi:refreshBaseData()
                        -- end
                    end
                end
            end
            socketHelper:useProc(tonumber(RemoveFirstChar(propId)),nil,callbackUseProc)
        end
        -- local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        -- if useWallId~=nowWallId and nowWallId ~= 0 or state == true then
        if useWallId~=nowWallId and nowWallId ~= 0 then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),usePropsCallback,getlocal("dialog_title_prompt"),getlocal("baseSkin_use_prompt",{getlocal(propCfg[propId].name)}),nil,layerNum+1)
        else
            usePropsCallback()
        end
    end
end

--更换已获得围墙
function baseWallVoApi:changeWall(wallId,callback,layerNum)
    if base.baseWallSwitch == 0 then--开完未开
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("funcWillOpen"),30)
        do return end
    end

    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.basewall then
                self:initData(sData.data.basewall)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("baseSkin_changeSuccess"),30)
                if callback then
                    callback()
                end
            --     -- 如果玩家游戏设置里面装扮的开关是关闭的，则需要提示玩家
            --     if worldBaseVoApi:getShowSkinFlag()~=true then
            --         local function setShowSkinSetting( ... )
            --             -- 先复位按钮状态，等数据返回成功之后再设置按钮状态
            --             local function gameSettingsCallback(fn,data)
            --                 if base:checkServerData(data)==true then
            --                     CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showBaseSkin,2)
            --                     CCUserDefault:sharedUserDefault():flush()
            --                     worldBaseVoApi:showBaseSkin(true)
            --                 end
            --             end
            --             local sid="s"..5
            --             local autoSwitch=1
            --             socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
            --         end
            --         smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),setShowSkinSetting,getlocal("dialog_title_prompt"),getlocal("player_skin_switch_prompt"),nil,layerNum+1,nil,nil,nil,getlocal("open_setting"))
            --     else
            --         -- 刷新世界地图上的建筑
                    worldBaseVoApi:refreshBaseData()
            --     end
            end
        end
    end
    socketHelper:baseWallChangeRequest(wallId,onRequestEnd)
end

function baseWallVoApi:getTotalBuffDescStr()
    local descTb = {}
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if attUpForAll then
        for k,v in pairs(attUpForAll) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(descTb,{strTb[1].."+"..strTb[2]})
            end
        end
    end
    if spAttUpAll then
        for k,v in pairs(spAttUpAll) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(descTb,{strTb[1].."+"..strTb[2]})
            end
        end
    end
    return descTb
end

function baseWallVoApi:getPropList(skinId)
    local temp = {}
    local temp1 = {}        --去重
    local statusCd = self:getWallDataById(skinId)
    local skinCfg = self:getWallCfgById(skinId)
    if skinCfg then
        local useDays = skinCfg.days
        local useProps = skinCfg.itemId
        for key, value in pairs(useDays) do
            local p = {}
            p[useProps[key]] = 1
            local state = -1  --未拥有
            local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(useProps[key]))) or 0
            if propNum > 0 then
                state = 1     --已经拥有
            end
            if not temp1[value] then
                temp1[value] = value
                temp[#temp + 1] = {pro = {p = p},day = value,state = state,propId = useProps[key]}
            end
        end
    end
    table.sort(temp,function(t1,t2)
        return t1.day < t2.day
    end)
    return temp
end

function baseWallVoApi:checkOwnSkin(skinId)
    local ownFlag = self:getWallDataById(skinId)
    if ownFlag ~= nil then
        return true
    end
    local cfg = self:getWallCfgById(skinId)
    local propId = tonumber(RemoveFirstChar(cfg.permanentProp))
    if bagVoApi:getItemNumId(propId) > 0 then
        return true
    end
    return false
end

function baseWallVoApi:getCurWallMoveSpeed()
    local moveSpeed = 0
    local curId= self:getUseWallId()
    if curId > 0 then
        local wallCfg = self:getWallCfgById(curId)
        local day = self:getWallDataById(curId)
        if wallCfg then
            if day == 0 or (day > 0 and wallCfg.useAttExist and wallCfg.useAttExist == 1) then
                if wallCfg.spAttUp1 and wallCfg.spAttUp1.moveSpeed then
                    moveSpeed = wallCfg.spAttUp1.moveSpeed
                end
            end
        end
    end
    return moveSpeed
end

function baseWallVoApi:getCurWallCapacityBonus()
    local capacityBonus = 0
    local curId= self:getUseWallId()
    if curId > 0 then
        local wallCfg = self:getWallCfgById(curId)
        local day = self:getWallDataById(curId)
        if wallCfg then
            if day == 0 or (day > 0 and wallCfg.useAttExist and wallCfg.useAttExist == 1) then
                if wallCfg.spAttUp1 and wallCfg.spAttUp1.capacityBonus then
                    capacityBonus = wallCfg.spAttUp1.capacityBonus
                end
            end
        end
    end
    return capacityBonus
end
