acHhzfUseSkillSD = smallDialog:new()

function acHhzfUseSkillSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=560
    self.thisH=500
	return nc
end

function acHhzfUseSkillSD:dispose()
    self = nil
end

function acHhzfUseSkillSD:init(layerNum)
    local vo = acHhzfVoApi:getAcVo()
    self.curSelectSkillIdTb = vo.skills_id
    self.curSelectIdx = 1
    self.layerNum = layerNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)

    local jpgBgSp = CCSprite:createWithSpriteFrameName("ac_hhzf_skill_banner.png")
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(self.thisW/2,self.thisH-55)
    self.bgLayer:addChild(jpgBgSp, 0)
    
    local titleLb = GetTTFLabel(getlocal("ac_hhzf_skill_ui_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
   
    self.tvH = self.thisH-50
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, self.tvH),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv,5)

    base:addNeedRefresh(self)
end

function acHhzfUseSkillSD:eventHandler(handler,fn,idx,cel)
    local cfg = acHhzfVoApi:getCfg()
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, self.tvH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acHhzfVoApi:getAcVo()
        local cfg = acHhzfVoApi:getCfg()
        local function selectFun(a,b,tag)
            self.curSelectIdx = tag
            self:updateUI()
        end
        self.posXTb = {self.thisW*0.2, self.thisW*0.5, self.thisW*0.8}
        local curSelectId = nil
        for i=1,3 do
            local bkgSp = G_addSp(cell, ccp(self.posXTb[i], self.tvH-36-50), i==3 and "ac_hhzf_skill_bkg3.png" or "ac_hhzf_skill_bkg2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum+1, touchNum=2, callFun=selectFun, tag=i})
            local curSkillId = self.curSelectSkillIdTb[i]
            local skillScale = curSkillId==0 and 0.6 or 1
            local skillIconStr = curSkillId==0 and "ac_hhzf_plus.png" or "ac_hhzf_skill_icon_"..curSkillId..".png"
            local skillNameStr = curSkillId==0 and getlocal("ac_hhzf_skill_type"..i) or getlocal("ac_hhzf_skill_name_"..curSkillId)
            local sp = G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5), skillIconStr, {anchorCcp=ccp(0.5,0.5), scale=skillScale})
            G_addWrapLb(bkgSp, ccp(-20, G_getH(bkgSp)+25-(i==3 and 20 or 0)), getlocal("ac_hhzf_fight_skill_type"..i), G_getLS(20,18), G_getW(bkgSp)+40, {anchorCcp=ccp(0, 1), lbType="center", fColor=i==3 and ccc3(101,227,254) or ccc3(255,227,122)})
            G_addWrapLb(bkgSp, ccp(-20, (i==3 and 20 or 0)), skillNameStr, G_getLS(20,18), G_getW(bkgSp)+40, {anchorCcp=ccp(0, 1), lbType="center"})
            if self.curSelectIdx==i then
                curSelectId = curSkillId
                G_addSp(bkgSp, G_getC(bkgSp), "ac_hhzf_skill_select.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
            end
        end
        local skillContentBkg = G_addScale9Sp(cell, ccp(self.thisW*0.5, 100), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW-20, 180), {anchorCcp=ccp(0.5,0), childNum=1})
        -- G_addSp(cell, ccp(self.posXTb[self.curSelectIdx], G_getPy(skillContentBkg)+G_getH(skillContentBkg)), "ac_hhzf_fight_skill_arrow.png", {anchorCcp=ccp(0.5,0), childNum=3})
        local skillIconSp=G_addSp(skillContentBkg, ccp(30, G_getH(skillContentBkg)*0.5), "ac_hhzf_skill_bkg2.png", {anchorCcp=ccp(0,0.5), childNum=1})
        G_addSp(skillIconSp, ccp(G_getW(skillIconSp)*0.5, G_getH(skillIconSp)*0.5), "ac_hhzf_skill_icon_"..curSelectId..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local skillNameLb=G_addWrapLb(skillContentBkg, ccp(160, G_getH(skillContentBkg)-20), getlocal("ac_hhzf_skill_name_"..curSelectId), 20, 360, {anchorCcp=ccp(0, 0.5),fColor = G_ColorEquipBlue})
        local skillCfg = cfg.skillList[curSelectId]
        local tb = {}
        for k,v in pairs(skillCfg.v) do
            local type = skillCfg.vt[k]
            table.insert(tb, type==1 and v or v*100)
        end
        local skillDescLb=G_addWrapLb(skillContentBkg, ccp(160, G_getH(skillContentBkg)*0.45), getlocal("ac_hhzf_skill_desc_"..curSelectId, tb), G_getLS(20,16), 360, {anchorCcp=ccp(0, 0.5)})

        local function sureFun()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData2(data)
                if ret==true and sData.data then
                    acHhzfVoApi:updateSpecialData(sData.data)
                    self:close()
                end
            end
            socketHelper2:seawarserver_useskill(realSwitchSubTab, curSelectId)
        end
        if skillCfg.t==2 then
            local cfgInfo = acHhzfVoApi:getSelectInfo()
            if cfgInfo.timeType>0 then
                local timeStr = G_formatActiveDate(cfgInfo.time)
                self.timeLb = G_addWrapLb(cell, ccp(10, 50), getlocal("ac_hhzf_skill_state"..cfgInfo.timeType, {timeStr}), 20, self.thisW-20, {anchorCcp=ccp(0, 0.5),fColor = cfgInfo.timeType==1 and G_ColorEquipGreen or G_ColorRed, lbType="center"})
            else
                G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5, 80), getlocal("ac_hhzf_fight_btn_use_skill"), "newUI_btn4.png", "newUI_btn4.png", sureFun, {anchorCcp=ccp(0.5,1), touchNum=3})
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acHhzfUseSkillSD:tick()
    if self.timeLb then
        local cfgInfo = acHhzfVoApi:getSelectInfo()
        if cfgInfo.timeType>0 then
            local timeStr = G_formatActiveDate(cfgInfo.time)
            self.timeLb:setString(getlocal("ac_hhzf_skill_state"..cfgInfo.timeType, {timeStr}))
            self.timeLb:setColor(cfgInfo.timeType==1 and G_ColorEquipGreen or G_ColorRed)
        elseif self.tv then
            self:updateUI()
        end
    end
end

function acHhzfUseSkillSD:updateUI()
    if self.timeLb then
        self.timeLb:removeFromParentAndCleanup(true)
        self.timeLb = nil
    end
    self.tv:reloadData()
end

function acHhzfUseSkillSD:dispose()
    base:removeFromNeedRefresh(self)
end


