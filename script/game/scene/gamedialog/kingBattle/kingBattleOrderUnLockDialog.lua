kingBattleOrderUnLockDialog = smallDialog:new()

function kingBattleOrderUnLockDialog:new(callFun)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.callFun=callFun
    nc.heroIconTb = {}
    return nc
end

function kingBattleOrderUnLockDialog:init(layerNum)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("kingBattle_smallBg.png", CCRect(7,70,524,10), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(540, 650)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    local posTb=ccp(dialogBg:getContentSize().width-30,dialogBg:getContentSize().height-23)
    local closeItem=G_addBtn(dialogBg, self.layerNum, ccp(0,0), "", "kingBattle_btnClose.png", "kingBattle_btnClose.png", touchLuaSpr, {anchorCcp=ccp(0.5,0.5), childNum=2})
    closeItem:setPosition(posTb)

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
    -- titleLb:setColor(ccc3(254,246,206))
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 22.5))
    
    local bkgW = self.bgLayer:getContentSize().width
    local bkgH = self.bgLayer:getContentSize().height - 55

    G_addLabelView(self.bgLayer, self.layerNum, ccp(20,bkgH-45), CCSizeMake(480,50), getlocal("ac_ryml_lb16_1"), {fontsize=16, lbType="left"})

    G_addWrapLb(self.bgLayer,ccp(20,bkgH-77),getlocal("ac_ryml_lb16_2"),16,480,{fColor=G_weakWarningColor,anchorCcp=ccp(0,0)})
    local vo=kingBattleVoApi:getAcVo()
    local cfg=vo.acCfg
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg["moneyType"][GetMoneyName()]
    local lv1,lv2 = kingBattleVoApi:getMoneyLevel()
    local costNum1=G_getMoney_ac(lv1)
    local costNum2=G_getMoney_ac(lv2)
    costNum1,mType = G_getMoneyName(lv1)
    costNum2,mType = G_getMoneyName(lv2)
    local vipPointNum1 = G_getVipPoint(lv1)
    local vipPointNum2 = G_getVipPoint(lv2)

    local leftBkgW=250
    local leftBkgH=340
    G_addScale9Sp(self.bgLayer, ccp(bkgW/2,bkgH-83), "newUI_bkg3.png", CCRect(9, 9, 2, 2), CCSizeMake(bkgW-15, leftBkgH+30), {anchorCcp=ccp(0.5,1), childNum=0} )
    -----left
    local leftBkg=G_addScale9Sp(self.bgLayer, ccp(20, bkgH-100), "acSjbzl_jp.png", CCRect(0,0,0,0), CCSizeMake(leftBkgW, leftBkgH), {anchorCcp=ccp(0,1)} )
    -- G_addScale9Sp(leftBkg, ccp(3, leftBkgH-3), "ac_ryml_lock_bkg1.png", CCRect(19,19,1,1), CCSizeMake(leftBkgW-5, 38), {anchorCcp=ccp(0,1)} )
    G_addLb(leftBkg, ccp(leftBkgW*0.18,leftBkgH-20), getlocal("ac_ryml_lb28"), G_getLS(20,18), {anchorCcp=ccp(0,0.5),fColor=ccc3(58,66,82)})
    G_addSp(leftBkg, ccp(leftBkgW*0.5,leftBkgH-20), "acSjbzl_box1.png", {anchorCcp=ccp(0.5, 1),scale=0.8})
    G_addWrapLb(leftBkg, ccp(20,leftBkgH-180), getlocal("ac_ryml_lb30_1",{costNum1}), G_getLS(16,14), leftBkgW-40, {anchorCcp=ccp(0,0.5),fColor=ccc3(58,66,82)})

    self.tvW=leftBkgW-10
    self.tvH=120
    self.tvLen=#FormatItem( cfg.extraGift1 )
    self.cellH=42
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,self.cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(leftBkg, ccp(10,10), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.cellH, self.tvLen)

    ------right
    local rightBkg=G_addScale9Sp(self.bgLayer, ccp(bkgW-20, bkgH-100), "acSjbzl_ry.png", CCRect(0,0,0,0), CCSizeMake(leftBkgW, leftBkgH), {anchorCcp=ccp(1,1)} )
    -- G_addScale9Sp(rightBkg, ccp(3, leftBkgH-3), "ac_ryml_lock_bkg2.png", CCRect(19,19,1,1), CCSizeMake(leftBkgW-5, 38), {anchorCcp=ccp(0,1)} )
    G_addLb(rightBkg, ccp(leftBkgW*0.18,leftBkgH-20), getlocal("ac_ryml_lb29"), G_getLS(20,18), {anchorCcp=ccp(0,0.5),fColor=ccc3(122,76,31)})
    G_addSp(rightBkg, ccp(leftBkgW*0.5,leftBkgH-20), "acSjbzl_box2.png", {anchorCcp=ccp(0.5, 1),scale=0.8})
    G_addWrapLb(rightBkg, ccp(20,leftBkgH-180), getlocal("ac_ryml_lb30_1",{costNum2}), G_getLS(16,14), leftBkgW-40, {anchorCcp=ccp(0,0.5),fColor=ccc3(122,76,31)})

    self.tvLen2=#FormatItem( cfg.extraGift2 )
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,self.cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(rightBkg, ccp(10,10), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.cellH, self.tvLen2)

    -- G_addSp(self.bgLayer, ccp(bkgW*0.5, bkgH*0.5), "ac_ryml_lock_or.png", {anchorCcp=ccp(0.5, 0.5)})

    ----btn
    local function goRecharge(tag)
        if kingBattleVoApi:getLockState()==0 then
            if G_curPlatName() == "0" then
                local function requestCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        self:close()
                        G_closeAllCommonDialog()
                    end
                end
                socketHelper:kingBattleOrderUnlock(tag == 1 and lv1 or lv2, tag == 1 and costNum1 or costNum2, requestCallBack)
            else
                local idx=kingBattleVoApi:getMoneyLevelCfg()[tag]
                local parStr=(zgmatchCfg.kingBattle+idx-1)
                G_gotoPay(idx,parStr,self.layerNum)
                self:close()
            end
        else
            local function realSwitchSubTab(fn, data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.kingBattle then
                    FormatItem2(sData.data.kingBattle.reward, true, true)
                    self.callFun()
                    self:close()
                end
            end
            socketHelper:kingBattleOrderBig(tag,realSwitchSubTab)
        end
    end

    local costStr1=mType.." "..costNum1
    local costStr2=mType.." "..costNum2

    if kingBattleVoApi:getLockState()~=0 then
        if vo.b[1]>vo.g[1] then
            costStr1=getlocal("ac_anniversary2_btn_get")
        end
        if vo.b[2]>vo.g[2] then
            costStr2=getlocal("ac_anniversary2_btn_get")
        end
    end

    local leftBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(bkgW*0.25,50), costStr1, "newUI_btn5.png", "newUI_btn5.png", goRecharge, {anchorCcp=ccp(0.5,0), tag=1})
    local rightBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(bkgW*0.75,50), costStr2, "newUI_btn4.png", "newUI_btn4.png", goRecharge, {anchorCcp=ccp(0.5,0), tag=2})
    G_addWrapLb(self.bgLayer, ccp(bkgW*0.5,30), getlocal("ac_ryml_lb27"), G_getLS(16,16), 580, {fColor=G_weakWarningColor,anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local vipPointSp1 = G_addSp(self.bgLayer, ccp(bkgW*0.25-25,100), "vipPoint.png", {noTouch=true,anchorCcp=ccp(0.5,0),scale=0.4})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(vipPointSp1)+25,G_getPy(vipPointSp1)+20), vipPointNum1, 18, 150, {anchorCcp=ccp(0,0.5)})
    local vipPointSp2 = G_addSp(self.bgLayer, ccp(bkgW*0.75-25,G_getPy(vipPointSp1)), "vipPoint.png", {noTouch=true,anchorCcp=ccp(0.5,0),scale=0.4})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(vipPointSp2)+25,G_getPy(vipPointSp2)+20), vipPointNum2, 18, 150, {anchorCcp=ccp(0,0.5)})

    if kingBattleVoApi:getLockState()~=0 then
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

function kingBattleOrderUnLockDialog:tvHandler(cell,idx,cellH)
    local vo=kingBattleVoApi:getAcVo()
    local cfg=vo.acCfg.extraGift1
    local rd = FormatItem(cfg, true ,true)[idx+1]
    local sp1 = G_addItem(cell, self.layerNum, ccp(10,0), 40, rd, {anchorCcp=ccp(0,0)})
    G_addWrapLb(cell, ccp(60,cellH*0.5), rd.name.." x"..rd.num, G_getLS(16,16), 160, {anchorCcp=ccp(0,0.5), lbType="left",fColor=ccc3(58,66,82)})
end

function kingBattleOrderUnLockDialog:tvHandler2(cell,idx,cellH)
    local vo=kingBattleVoApi:getAcVo()
    local cfg=vo.acCfg.extraGift2

    local rd = FormatItem( cfg, true ,true)[idx+1]
    local sp1 = G_addItem(cell, self.layerNum, ccp(10,0), 40, rd, {anchorCcp=ccp(0,0)})
    G_addWrapLb(cell, ccp(60,cellH*0.5), rd.name.." x"..rd.num, G_getLS(16,16), 160, {anchorCcp=ccp(0,0.5), lbType="left",fColor=ccc3(122,76,31)})
end

