acHhzfSetSkillSD = smallDialog:new()

function acHhzfSetSkillSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=560
    self.thisH=500
	return nc
end

function acHhzfSetSkillSD:dispose()
    self = nil
end

function acHhzfSetSkillSD:init(layerNum)
    local vo = acHhzfVoApi:getAcVo()
    self.curSelectSkillIdTb = vo.skills_id
    self.oldSkillTb = G_clone(vo.skills_id)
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
        self:close2()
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
        if self.curSelectSkillIdTb[1]==0 or self.curSelectSkillIdTb[2]==0 or self.curSelectSkillIdTb[3]==0 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_hhzf_skill_tips6"), 28)
            return
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                self.oldSkillTb = G_clone(vo.skills_id)
                self:close2()
            end
        end
        socketHelper:seawar_setskill(self.curSelectSkillIdTb, realSwitchSubTab)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, 80), getlocal("collect_border_save"), "newUI_btn6.png", "newUI_btn6.png", sureFun, {anchorCcp=ccp(0.5,1), touchNum=3})

    local function cancelFun()
        self:close2()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, 80), getlocal("cancel"), "newUI_btn4.png", "newUI_btn4.png", cancelFun, {anchorCcp=ccp(0.5,1), touchNum=3})
end

function acHhzfSetSkillSD:close2()
    local isFull = true
    local isSame = true
    for k,v in pairs(self.curSelectSkillIdTb) do
        if v==0 then
            isFull=false
        end
        if v~=self.oldSkillTb[k] then
            isSame = false
        end
    end
    local function closeFun()
        self:close()
    end
    if isFull==false then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),closeFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_skill_tips3"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        return
    end
    if isSame==false then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),closeFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_skill_tips4"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        return
    end
    closeFun()
end

function acHhzfSetSkillSD:eventHandler(handler,fn,idx,cel)
    local cfg = acHhzfVoApi:getCfg()
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, self.tvH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function selectFun(a,b,tag)
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetSkill2SD"
            local sDialog = acHhzfSetSkill2SD:new()
            sDialog:init(self.layerNum + 1, tag, function(idx, skillId)
                self.curSelectSkillIdTb[idx] = skillId
                self:updateUI()
            end)
        end
        self.posXTb = {self.thisW*0.2, self.thisW*0.5, self.thisW*0.8}
        for i=1,3 do
            local bkgSp = G_addSp(cell, ccp(self.posXTb[i], self.tvH-36-50), i==3 and "ac_hhzf_skill_bkg3.png" or "ac_hhzf_skill_bkg2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum+1, touchNum=2, callFun=selectFun, tag=i})
            local curSkillId = self.curSelectSkillIdTb[i]
            local skillScale = curSkillId==0 and 0.6 or 1
            local skillIconStr = curSkillId==0 and "ac_hhzf_plus.png" or "ac_hhzf_skill_icon_"..curSkillId..".png"
            local skillNameStr = curSkillId==0 and getlocal("ac_hhzf_skill_type"..i) or getlocal("ac_hhzf_skill_name_"..curSkillId)
            local sp = G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5), skillIconStr, {anchorCcp=ccp(0.5,0.5), scale=skillScale})
            G_addWrapLb(bkgSp, ccp(-20, G_getH(bkgSp)+25-(i==3 and 20 or 0)), getlocal("ac_hhzf_fight_skill_type"..i), G_getLS(20,18), G_getW(bkgSp)+40, {anchorCcp=ccp(0, 1), lbType="center", fColor=i==3 and ccc3(101,227,254) or ccc3(255,227,122)})
            G_addWrapLb(bkgSp, ccp(-20, (i==3 and 20 or 0)), skillNameStr, G_getLS(20,18), G_getW(bkgSp)+40, {anchorCcp=ccp(0, 1), lbType="center"})
        end

        local topBkg = G_addScale9Sp(cell, ccp(self.thisW*0.5, 0), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW-20, 100), {anchorCcp=ccp(0.5,0), childNum=1})
        G_addWrapLb(topBkg, ccp(10, G_getH(topBkg)*0.5), getlocal("ac_hhzf_skill_ui_desc1"), G_getLS(20,18), G_getW(topBkg)-20, {anchorCcp=ccp(0, 0.5), lbType="center",fColor = G_ColorEquipOrange})

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acHhzfSetSkillSD:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end



