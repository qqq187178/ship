-- 活动 龙舟竞赛 前往获取道具的弹板
acLzjsGetPropSD=newSmallDialog:new()

function acLzjsGetPropSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acXwtb/acXwtb2")
    G_ap("public/acFhjtb/acFhjtbImages")
    G_ap("public/daily_task_image_2016")
	return nc
end

function acLzjsGetPropSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    -- wType : 1为常驻功能, 没有则是活动
    self.showData = {
        tjlb={key = "tjlb", name = "activity_tjlb_title", icon = "ac_2022FH_zbx.png",isAc = false, switch = base.tjlb, lvLimit = 20},
        activeTask={key = "activeTask", name = "ac_activeTask_title", icon = "ac_2022FH_ycy.png"},
    }
    
    self.acType = self.dataTb.acType
    self.wayTb = self.dataTb.wayTb
    self.showAcIcon = self.dataTb.showAcIcon
    self.bgStr = self.dataTb.bgStr
    self:initActiveData()
end

function acLzjsGetPropSD:initActiveData()
    local isShow = true
    if self.acType then
        local acVo = activityVoApi:getActivityVo(self.acType)
        if acVo and activityVoApi:isStart(acVo) == true then
        else
            isShow = false
        end
    end
    if isShow == true then
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width, self.bgSize.height - 60 - 20),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(ccp(0,20))
        self.bgLayer:addChild(self.tv,5)
    end
end

function acLzjsGetPropSD:eventHandler(handler,fn,idx,cel)
    local cellH = 105
    if fn=="numberOfCellsInTableView" then
        return #self.wayTb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgSize.width, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local key = self.wayTb[idx + 1]
        local showData = self.showData[key]
        local function bgTouch()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                local acVo = activityVoApi:getActivityVo(showData.key)

                -- 开关没开
                if (showData.isAc == false and showData.switch and showData.switch == 0) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                    return
                end
                -- 活动已经结束了
                if (showData.isAc == nil and activityVoApi:checkActivityEffective(showData.key) == false) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
                    return
                end
                -- 等级不够
                if (showData.isAc == false and showData.lvLimit and playerVoApi:getPlayerLevel() < showData.lvLimit) or (showData.isAc == nil and acVo and acVo.acCfg and acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_explore_unlock",{acVo.acCfg.levelLimit}),30)
                    return
                end

                self:goToFunc(key)
            end
        end

        local bkg = LuaCCSprite:createWithSpriteFrameName(self.bgStr..key..".png", bgTouch)
        bkg:setPosition(ccp(self.bgSize.width/2, cellH))
        bkg:setAnchorPoint(ccp(0.5, 1))
        bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        cell:addChild(bkg, 2)

        -- 获取途径对应的图标
        if self.showAcIcon == true then
        
        end

        local lbBeginX = 120
        -- 名字
        local title = showData.name
        local namelb = G_addWrapLb(bkg, ccp(lbBeginX, 60), getlocal(title), G_getLS(26,22), 200, {fColor=ccc3(244, 237, 154), lbType="left",anchorCcp=ccp(0,0.5)})

        -- 前往图标
        G_addSp(bkg, ccp(G_getW(bkg)-20, G_getH(bkg)/2), "newUI_goto.png", {anchorCcp=ccp(1,0.5)})

        -- 开启时间
        local timestr = self:getAcTime(self.wayTb[idx +1])
        local timelb = G_addWrapLb(bkg, ccp(lbBeginX, 20), getlocal(timestr), G_getLS(22,18), 350, {lbType="left",anchorCcp=ccp(0,0.5)}) 

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

-- 活动时间
function acLzjsGetPropSD:getAcTime(key)
    local acData = self.showData[key]
    if acData.isAc == false then
        if acData.switch then
            if acData.switch == 1 then
                return getlocal("building_auto_upgrade_on")
            else
                return getlocal("not_open")
            end
        else
            return getlocal("building_auto_upgrade_on")
        end
    else
        local acVo = activityVoApi:getActivityVo(key)
        if acVo == nil then
            return getlocal("not_open")
        else
            return activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
        end
    end
end

-- 界面跳转
function acLzjsGetPropSD:goToFunc(key)
    self:close()
    G_closeAllCommonDialog()
    local layerNum = self.layerNum
    local closeCallFunc = function()
        
    end

    if key == "tjlb" then
        mainUiQuickBtn:showDailyHappy("tjlb")
    elseif key == "activeTask" then
        require("luascript/script/game/gamemodel/activity/acActiveTaskVoApi")
        acActiveTaskVoApi:showDialog(layerNum+1,closeCallFunc)
    end
end

function acLzjsGetPropSD:dispose(key)
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    G_rp("public/acXwtb/acXwtb2")
    G_rp("public/acFhjtb/acFhjtbImages")
    G_rp("public/daily_task_image_2016")
end
