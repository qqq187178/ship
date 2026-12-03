acHhzfFightSpeedSD = smallDialog:new()

function acHhzfFightSpeedSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=560
    self.thisH=350
	return nc
end

function acHhzfFightSpeedSD:dispose()
    self = nil
end

function acHhzfFightSpeedSD:init(layerNum, costItemId, descStr, needNum, callBack)
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    self.costItemId = costItemId
    self.needNum = needNum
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
    
    local titleLb = GetTTFLabel(getlocal("dialog_title_prompt"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
   
    local skillContentBkg = G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-G_getLS(50,80)), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW-20, 160), {anchorCcp=ccp(0.5,1), childNum=1})
    -- local itemNameStr = getlocal("ac_hhzf_item_name_"..(isBack and "p5" or "p3"))
    local descLb1=G_addWrapLb(skillContentBkg, ccp(20, G_getH(skillContentBkg)*0.5), descStr, 22, G_getW(skillContentBkg)-40, {anchorCcp=ccp(0, 0.5), lbType="center"})
   
    local needNum = needNum or 1
    local hasNum = acHhzfVoApi:getPropNumById(costItemId)
    local function moveFun()
        if callBack then
            callBack()
        end
        self:close()
    end
    local iconSp = G_addSp(self.bgLayer, ccp(self.thisW*0.25-5, 100), "ac_hhzf_item_"..costItemId..".png", {anchorCcp=ccp(1,0.5), childNum=1, scale=0.4})
    local costStr = hasNum.."/"..needNum
    G_addLb(self.bgLayer, ccp(self.thisW*0.25+5, 100), costStr, G_getLS(20,18), {anchorCcp=ccp(0.25, 0.5)})
    local moveBtn,menu,btnLb = G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, 80), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", moveFun, {anchorCcp=ccp(0.5,1), touchNum=3})
    moveBtn:setEnabled(hasNum>=needNum)
    self.moveBtn = moveBtn
    self.btnLb = btnLb
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, 80), getlocal("cancel"), "newUI_btn4.png", "newUI_btn4.png", function() self:close() end, {anchorCcp=ccp(0.5,1), touchNum=3})

    base:addNeedRefresh(self)
end

function acHhzfFightSpeedSD:tick()
    if self.costItemId and self.costItemId=="p2" and self.btnLb then
        if base.serverTime-acHhzfVoApi:getFightVoApi().moveTs<8 then
            self.moveBtn:setEnabled(false)
            btnStr = acHhzfVoApi:getFightVoApi().moveTs+8 - base.serverTime
        else
            self.btnLb:setString(getlocal("confirm"))
            local needNum = self.needNum or 1
            local hasNum = acHhzfVoApi:getPropNumById(self.costItemId)
            self.moveBtn:setEnabled(hasNum>=needNum)
        end
    end
end


function acHhzfFightSpeedSD:dispose()
    base:removeFromNeedRefresh(self)
end


