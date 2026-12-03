acHhzfUseMoveSD = smallDialog:new()

function acHhzfUseMoveSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=560
    self.thisH=G_getLS(450,500)
	return nc
end

function acHhzfUseMoveSD:dispose()
    self = nil
end

function acHhzfUseMoveSD:init(layerNum)
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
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
    
    local titleLb = GetTTFLabel(getlocal("ac_hhzf_fight_move_btn"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
   
    local skillContentBkg = G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-G_getLS(50,80)), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW-20, G_getLS(250, 280)), {anchorCcp=ccp(0.5,1), childNum=1})
    local descLb1=G_addWrapLb(skillContentBkg, ccp(10, G_getH(skillContentBkg)-100), getlocal("ac_hhzf_fight_move_desc1", {cfg.useMoveLimit}), G_getLS(20,18), G_getW(skillContentBkg)-20, {anchorCcp=ccp(0, 0.5)})
    local descLb2=G_addWrapLb(skillContentBkg, ccp(10, G_getH(skillContentBkg)-G_getLS(170,220)), getlocal("ac_hhzf_fight_move_desc2"), G_getLS(20,18), G_getW(skillContentBkg)-20, {anchorCcp=ccp(0, 0.5), fColor=G_ColorOrange})
    self.descLb3=G_addWrapLb(skillContentBkg, ccp(10, -20), "", G_getLS(20,18), G_getW(skillContentBkg)-20, {anchorCcp=ccp(0, 0.5), fColor=G_ColorOrange, lbType="center"})
    
    local needNum = acHhzfVoApi:getNeedMoveNum("b1")
    local hasNum = acHhzfVoApi:getPropNumById("p1")
    local function moveFun()
        if hasNum<needNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_item_no_have", {getlocal("ac_hhzf_item_name_p1")}),30)
            return
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_move_success"),30)

                local vo = acHhzfVoApi:getAcVo()
                acHhzfVoApi:checkMove(vo.x, vo.y)
                acHhzfVoApi:getFightVoApi():setMoveEff(vo.x.."-"..vo.y, baseMoveVoApi:getUseMoveId())
                self:close()

                acHhzfVoApi:getFightVoApi().moveTs = base.serverTime
            end
        end
        socketHelper2:seawarserver_basemove(realSwitchSubTab)
    end
    local iconSp = G_addSp(self.bgLayer, ccp(self.thisW*0.25, 100), "ac_hhzf_item_p1.png", {anchorCcp=ccp(1,0.5), childNum=1, scale=0.4})
    local costStr = hasNum.."/"..needNum
    local ax = 0
    if needNum<1 then
        costStr = getlocal("daily_lotto_tip_2")
        iconSp:setVisible(false)
        ax = 0.5
    end
    G_addLb(self.bgLayer, ccp(self.thisW*0.25, 100), costStr, G_getLS(20,18), {anchorCcp=ccp(ax, 0.5)})
    local moveBtn,menu,btnLb = G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, 80), getlocal("ac_hhzf_fight_move_btn"), "newUI_btn5.png", "newUI_btn5.png", moveFun, {anchorCcp=ccp(0.5,1), touchNum=3})
    moveBtn:setEnabled(false)
    self.moveBtn = moveBtn
    self.btnLb = btnLb
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, 80), getlocal("cancel"), "newUI_btn4.png", "newUI_btn4.png", function() self:close() end, {anchorCcp=ccp(0.5,1), touchNum=3})

    base:addNeedRefresh(self)
end

function acHhzfUseMoveSD:tick()
    local btnStr = getlocal("ac_hhzf_fight_move_btn")
    if self.descLb3 then
        local vo = acHhzfVoApi:getAcVo()
        local cfg = acHhzfVoApi:getCfg()
        local moveCd = vo.ast + cfg.useMoveLimit - base.serverTime
        if moveCd>0 then
            self.descLb3:setString(getlocal("ac_hhzf_fight_move_desc3", {G_formatActiveDate(moveCd)}))
            if self.moveBtn then
                self.moveBtn:setEnabled(false)
            end
        else
            self.descLb3:setString("")
            if self.moveBtn then
                local needNum = acHhzfVoApi:getNeedMoveNum("b1")
                local hasNum = acHhzfVoApi:getPropNumById("p1")
                if hasNum>=needNum then
                    if base.serverTime-acHhzfVoApi:getFightVoApi().moveTs<8 then
                        self.moveBtn:setEnabled(false)
                        btnStr = acHhzfVoApi:getFightVoApi().moveTs+8 - base.serverTime
                    else
                        self.moveBtn:setEnabled(true)
                    end
                else
                    self.moveBtn:setEnabled(false)
                end
            end
        end
    end
    if self.btnLb then
        self.btnLb:setString(btnStr)
    end
end

function acHhzfUseMoveSD:dispose()
    base:removeFromNeedRefresh(self)
end


