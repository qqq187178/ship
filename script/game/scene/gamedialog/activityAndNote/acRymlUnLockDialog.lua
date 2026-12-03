acRymlUnLockDialog = smallDialog:new()

function acRymlUnLockDialog:new(callFun)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.callFun=callFun
    nc.heroIconTb = {}
    return nc
end

function acRymlUnLockDialog:init(layerNum)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ryml_lock_bkg.png", CCRect(240, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(620, 800)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    local posTb=ccp(dialogBg:getContentSize().width-12,dialogBg:getContentSize().height-8)
    btn=G_addBtn(dialogBg, self.layerNum, posTb, "", "ac_ryml_lock_close.png", "ac_ryml_lock_close.png", touchLuaSpr, {anchorCcp=ccp(1,1), childNum=2})
    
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
    
    --------------------------------------------------
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(self.bgLayer:getContentSize().width-30, self.bgLayer:getContentSize().height-80), 3, "ac_ryml_new_info")

    local titleLb = GetTTFLabel(getlocal("ac_ryml_lb12"), G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setColor(ccc3(254,246,206))
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local bkgW = self.bgLayer:getContentSize().width
    local bkgH = self.bgLayer:getContentSize().height - 40

    G_addLabelView(self.bgLayer, self.layerNum, ccp(30,bkgH-120), CCSizeMake(520,105), getlocal("ac_ryml_lb16"), {fontsize=G_getLS(20,16), lbType="left"})

    local vo=acRymlVoApi:getAcVo()
    local cfg=vo.acCfg
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg["moneyType"][GetMoneyName()]
    local costNum1=G_getMoney_ac(cfg.needDiamond[1])
    local costNum2=G_getMoney_ac(cfg.needDiamond[2])
    local costGold1=G_getGold_ac(cfg.needDiamond[1])
    local costGold2=G_getGold_ac(cfg.needDiamond[2])

    -----left
    local leftBkgW=260
    local leftBkgH=480
    local leftBkg=G_addScale9Sp(self.bgLayer, ccp(20, bkgH-120), "ac_ryml_lock_bkg11.png", CCRect(50,40,1,1), CCSizeMake(leftBkgW, leftBkgH), {anchorCcp=ccp(0,1)} )
    G_addScale9Sp(leftBkg, ccp(3, leftBkgH-3), "ac_ryml_lock_bkg1.png", CCRect(19,19,1,1), CCSizeMake(leftBkgW-5, 38), {anchorCcp=ccp(0,1)} )
    G_addLb(leftBkg, ccp(leftBkgW*0.5,leftBkgH-20), getlocal("ac_ryml_lb28"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    G_addSp(leftBkg, ccp(leftBkgW*0.5,leftBkgH-50), "ac_ryml_lock_box1.png", {anchorCcp=ccp(0.5, 1)})
    G_addWrapLb(leftBkg, ccp(10,leftBkgH-260), getlocal("ac_ryml_lb30",{costNum1,costGold1}), G_getLS(22,18), leftBkgW-20, {anchorCcp=ccp(0,0.5), fColor=ccc3(205,253,255)})

    self.tvW=leftBkgW-10
    self.tvH=180
    self.tvLen=#FormatItem( cfg.extraGift1 )
    self.cellH=60
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,self.cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(leftBkg, ccp(10,10), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.cellH, self.tvLen)

    ------right
    local rightBkg=G_addScale9Sp(self.bgLayer, ccp(bkgW-20, bkgH-120), "ac_ryml_lock_bkg22.png", CCRect(50,40,1,1), CCSizeMake(leftBkgW, leftBkgH), {anchorCcp=ccp(1,1)} )
    G_addScale9Sp(rightBkg, ccp(3, leftBkgH-3), "ac_ryml_lock_bkg2.png", CCRect(19,19,1,1), CCSizeMake(leftBkgW-5, 38), {anchorCcp=ccp(0,1)} )
    G_addLb(rightBkg, ccp(leftBkgW*0.5,leftBkgH-20), getlocal("ac_ryml_lb29"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(243,209,92)})
    G_addSp(rightBkg, ccp(leftBkgW*0.5,leftBkgH-50), "ac_ryml_lock_box2.png", {anchorCcp=ccp(0.5, 1)})
    G_addWrapLb(rightBkg, ccp(10,leftBkgH-260), getlocal("ac_ryml_lb30",{costNum2,costGold2}), G_getLS(22,18), leftBkgW-20, {anchorCcp=ccp(0,0.5), fColor=ccc3(243,209,92)})

    self.tvLen2=#FormatItem( cfg.extraGift2 )
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,self.cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(rightBkg, ccp(10,10), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.cellH, self.tvLen2)

    G_addSp(self.bgLayer, ccp(bkgW*0.5, bkgH*0.5), "ac_ryml_lock_or.png", {anchorCcp=ccp(0.5, 0.5)})

    ----btn
    local function goRecharge(tag)
        if acRymlVoApi:getLockState()==0 then
            self:close()
            G_closeAllCommonDialog()
            local idx=cfg.needDiamond[tag]
            local parStr=(zgmatchCfg.ryml+idx-1)

            G_goZeroPay(idx,parStr,self.layerNum)
        else
            local function realSwitchSubTab(fn, data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ryml then
                    acRymlVoApi:updateData(sData.data.ryml)
                    FormatItem2(sData.data.ryml.reward, true, true)
                    self.callFun()
                    self:close()
                end
            end
            socketHelper:ryml_big(tag,realSwitchSubTab)
        end
    end

    local costStr1=mType.." "..costNum1
    local costStr2=mType.." "..costNum2

    if acRymlVoApi:getLockState()~=0 then
        if vo.b[1]>vo.g[1] then
            costStr1=getlocal("ac_anniversary2_btn_get")
        end
        if vo.b[2]>vo.g[2] then
            costStr2=getlocal("ac_anniversary2_btn_get")
        end
    end

    local leftBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(bkgW*0.25,80), costStr1, "common_bb_btn.png", "common_bb_btnDown.png", goRecharge, {anchorCcp=ccp(0.5,0), tag=1})
    local rightBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(bkgW*0.75,80), costStr2, "common_by_btn.png", "common_by_btnDown.png", goRecharge, {anchorCcp=ccp(0.5,0), tag=2})
    G_addWrapLb(self.bgLayer, ccp(bkgW*0.5,50), getlocal("ac_ryml_lb27"), G_getLS(22,18), 580, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(227,139,105), lbType="center"})
    
    if acRymlVoApi:getLockState()~=0 then
        leftBtn:setEnabled(false)
        rightBtn:setEnabled(false)
        if vo.b[1]>vo.g[1] then
            leftBtn:setEnabled(true)
        end
        if vo.b[2]>vo.g[2] then
            rightBtn:setEnabled(true)
        end
    end
end

function acRymlUnLockDialog:tvHandler(cell,idx,cellH)
    local vo=acRymlVoApi:getAcVo()
    local cfg=vo.acCfg.extraGift1

    local rd = FormatItem( cfg, true ,true)[idx+1]
    local sp1 = G_addItem(cell, self.layerNum, ccp(10,0), 55, rd, {anchorCcp=ccp(0,0)})
    G_addWrapLb(cell, ccp(80,cellH*0.5), rd.name.." x"..rd.num, G_getLS(18,16), 160, {anchorCcp=ccp(0,0.5), lbType="left"})
end

function acRymlUnLockDialog:tvHandler2(cell,idx,cellH)
    local vo=acRymlVoApi:getAcVo()
    local cfg=vo.acCfg.extraGift2

    local rd = FormatItem( cfg, true ,true)[idx+1]
    local sp1 = G_addItem(cell, self.layerNum, ccp(10,0), 55, rd, {anchorCcp=ccp(0,0)})
    G_addWrapLb(cell, ccp(80,cellH*0.5), rd.name.." x"..rd.num, G_getLS(18,16), 160, {anchorCcp=ccp(0,0.5), lbType="left"})
end

