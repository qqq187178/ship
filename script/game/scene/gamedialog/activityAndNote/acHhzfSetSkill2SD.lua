acHhzfSetSkill2SD = smallDialog:new()

function acHhzfSetSkill2SD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=560
    self.thisH=G_getLS(580, 620)
	return nc
end

function acHhzfSetSkill2SD:dispose()
    self = nil
end

function acHhzfSetSkill2SD:init(layerNum, skillType, callFun)
    self.skillType = skillType
    self.curSelectIdx = 1
    self.callFun = callFun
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

    local jpgBgSp = CCSprite:createWithSpriteFrameName("ac_hhzf_skill_banner2.png")
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(self.thisW/2,self.thisH-55)
    self.bgLayer:addChild(jpgBgSp, 0)
    
    local titleLb = GetTTFLabel(getlocal("ac_hhzf_skill_ui_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    self.tvH = self.thisH-120-50
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, self.tvH),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,120))
    self.bgLayer:addChild(self.tv,5)

    local function sureFun()
        local cfg = acHhzfVoApi:getCfg()
        local skillId = cfg.skills[self.skillType][self.curSelectIdx]
        self.callFun(self.skillType, skillId)
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, 80), getlocal("ac_hhzf_skill_ui_btn_zb"), "newUI_btn5.png", "newUI_btn5.png", sureFun, {anchorCcp=ccp(0.5,1), touchNum=3})

    local function cancelFun()
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, 80), getlocal("cancel"), "newUI_btn4.png", "newUI_btn4.png", cancelFun, {anchorCcp=ccp(0.5,1), touchNum=3})
end

function acHhzfSetSkill2SD:eventHandler(handler,fn,idx,cel)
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
        local skillIdTb = cfg.skills[self.skillType]
        local function selectFun(a,b,tag)
            print(tag)
            self.curSelectIdx = tag
            self:updateUI()
        end
        local backSprie=G_addScale9Sp(cell, ccp(10,0), "ac_hhzf_content_bkg.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-20,180), {anchorCcp=ccp(0,0), chilNum=0, opacity=255} )
        local mBkg2=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
        local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("ac_hhzf_skill_ui_title2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
        local icon=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5,50), "ac_hhzf_skill_bkg.png", {anchorCcp=ccp(0.5,0), childNum=3})

        self.posXTb = {self.thisW*0.2, self.thisW*0.5, self.thisW*0.8}
        for i=1,3 do
            local skillId = skillIdTb[i]
            local iconBkgPic = "ac_hhzf_skill_bkg2.png"
            local bkgSp = G_addSp(cell, ccp(self.posXTb[i], 100), iconBkgPic, {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum+1, touchNum=2, callFun=selectFun, tag=i})
            if vo.skills_id[self.skillType]==skillId then
                G_addSp(bkgSp, G_getC(bkgSp), "ac_hhzf_skill_cur.png", {anchorCcp=ccp(0.5,0.5), childNum=0})
            end
            G_addSp(bkgSp, G_getC(bkgSp), "ac_hhzf_skill_icon_"..skillId..".png", {anchorCcp=ccp(0.5,0.5), childNum=2})
            G_addWrapLb(bkgSp, ccp(-20, 0), getlocal("ac_hhzf_skill_name_"..skillId), G_getLS(20,18), G_getW(bkgSp)+40, {anchorCcp=ccp(0, 1), lbType="center"})
            if self.curSelectIdx==i then
                G_addSp(bkgSp, G_getC(bkgSp), "ac_hhzf_skill_select.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
            end
        end

        local curSkillId = skillIdTb[self.curSelectIdx]
        local skillContentBkg = G_addScale9Sp(cell, ccp(self.thisW*0.5, self.tvH-30), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW-20, 120), {anchorCcp=ccp(0.5,1), childNum=1, opacity=0})
        local skillIconSp=G_addSp(skillContentBkg, ccp(30, G_getH(skillContentBkg)*0.5), "ac_hhzf_skill_bkg2.png", {anchorCcp=ccp(0,0.5), childNum=1})
        G_addSp(skillIconSp, ccp(G_getW(skillIconSp)*0.5, G_getH(skillIconSp)*0.5), "ac_hhzf_skill_icon_"..curSkillId..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local skillNameLb=G_addWrapLb(skillContentBkg, ccp(160, G_getH(skillContentBkg)-20), getlocal("ac_hhzf_skill_name_"..curSkillId), 20, 360, {anchorCcp=ccp(0, 0.5),fColor = G_ColorEquipBlue})
        local skillCfg = cfg.skillList[curSkillId]
        local tb = {}
        for k,v in pairs(skillCfg.v) do
            local type = skillCfg.vt[k]
            table.insert(tb, type==1 and v or v*100)
        end
        local skillDescLb=G_addWrapLb(skillContentBkg, ccp(160, 80), getlocal("ac_hhzf_skill_desc_"..curSkillId, tb), G_getLS(18,16), 360, {anchorCcp=ccp(0, 1)})
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acHhzfSetSkill2SD:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

