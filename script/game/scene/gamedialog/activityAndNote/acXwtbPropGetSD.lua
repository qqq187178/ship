acXwtbPropGetSD=newSmallDialog:new()

function acXwtbPropGetSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acXwtbPropGetSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.showData = {
        xwtb={key = "xwtb", name = "activity_xwtb2_title", icon = "ac_xwtb2_propGet_xwtb.png"},
        tjlb={key = "tjlb", name = "activity_tjlb_title", icon = "ac_xwtb2_propGet_tjlb.png",isAc = false, switch = base.tjlb, lvLimit = 20},
    }
    
    self.acType = self.dataTb.acType
    self:initActiveData()
end

function acXwtbPropGetSD:initActiveData()
    local acVo = activityVoApi:getActivityVo(self.acType)
    if acVo and activityVoApi:isStart(acVo) == true then
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width, self.bgSize.height - 50 - 20),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(ccp(0,20))
        self.bgLayer:addChild(self.tv,5)
    end
end

function acXwtbPropGetSD:eventHandler(handler,fn,idx,cel)
    local acVo = activityVoApi:getActivityVo(self.acType)
    local cfg = acVo.acCfg
    
    local cellH = 130
    if fn=="numberOfCellsInTableView" then
        return #cfg.getActive
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgSize.width, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local key = cfg.getActive[idx + 1]
        local showData = self.showData[key]
        local function bgTouch()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                local acVo = activityVoApi:getActivityVo(showData.key)

                if (showData.isAc and showData.isAc == false and showData.switch == 0) or (showData.isAc == nil and activityVoApi:checkActivityEffective(showData.key) == false) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
                    return
                end
                if (showData.isAc and showData.isAc == false and playerVoApi:getPlayerLevel() < showData.lvLimit) or (showData.isAc == nil and acVo and acVo.acCfg and acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_explore_unlock",{acVo.acCfg.levelLimit}),30)
                    return
                end

                self:goToFunc(key)
            end
        end
      
        local bkg = LuaCCSprite:createWithSpriteFrameName("ac_xwtb2_get_cell.png", bgTouch)
        bkg:setPosition(ccp(self.bgSize.width/2, cellH))
        bkg:setAnchorPoint(ccp(0.5, 1))
        bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        cell:addChild(bkg, 2)

        -- 图标和名字
        local picname, title = showData.icon, showData.name
        G_addSp(bkg, ccp(95, 55), picname, {anchorCcp=ccp(0.5,0.5)} )
        local namelb = G_addWrapLb(bkg, ccp(170, 60), getlocal(title), G_getLS(26,22), 200, {fColor=ccc3(244, 237, 154), lbType="left",anchorCcp=ccp(0,0.5)})

        -- 前往图标
        G_addSp(bkg, ccp(500, 60), "newUI_goto.png", {anchorCcp=ccp(0.5,0.5)})

        -- 开启时间
        local timestr = self:getAcTime(cfg.getActive[idx +1])
        local timelb = G_addWrapLb(bkg, ccp(170, 20), getlocal(timestr), G_getLS(22,18), 350, {lbType="left",anchorCcp=ccp(0,0.5)})   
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
function acXwtbPropGetSD:getAcTime(key)
    local acData = self.showData[key]
    if acData.isAc == false then
        if acData.switch == 1 then
            return getlocal("building_auto_upgrade_on")
        else
            return getlocal("not_open")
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
function acXwtbPropGetSD:goToFunc(key)
    self:close()
    G_closeAllCommonDialog()

    if key == "tjlb" then
        mainUiQuickBtn:showDailyHappy("tjlb")
    elseif key == "xwtb" then
        acXwtbVoApi:showDialog(self.layerNum + 1, 1)
    end
end