
acLhljBzdlDialog=newSmallDialog:new()

function acLhljBzdlDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/lhljBzdl")

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acLhljBzdlDialog:initTableView()
    
end

function acLhljBzdlDialog:initContent()
    local function touch()
        self:close()
    end
    self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
    self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.forbidLayer:setContentSize(G_VisibleSize)
    self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    self.dialogLayer:addChild(self.forbidLayer);

    self.bgLayer:setVisible(false)

    local vo=acLhljBzdlVoApi:getAcVo()
    local cfg=acLhljBzdlVoApi:getCfg()
    self.showIdx = vo.day or 1


    self.bkgSp = G_addSp(self.dialogLayer, ccp(G_SW*0.5, G_SH*0.5+50), "aclhljBzdlBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=3, layerNum=self.layerNum})
    local bkgH = G_getH(self.bkgSp)
    if G_getCurChoseLanguage()=="cn" then
        G_addSp(self.bkgSp, ccp(50, bkgH-150), "aclhljBzdl_lb_cn.png", {anchorCcp=ccp(0,0.5)})
    end
    local lbBkg = G_addSp(self.bkgSp, ccp(48, bkgH-210), "aclhljBzdl_lbBkg.png", {anchorCcp=ccp(0,1)})
    G_addLb(lbBkg, ccp(10+3,G_getH(lbBkg)*0.5+2-3), getlocal("mainUI_btn_name_other"), 22,{anchorCcp=ccp(0,0.5),fColor=ccc3(52,17,9)})
    G_addLb(lbBkg, ccp(10,G_getH(lbBkg)*0.5+2), getlocal("mainUI_btn_name_other"), 22,{anchorCcp=ccp(0,0.5)})

    G_addBtn(self.bkgSp, self.layerNum, ccp(572, bkgH-143), "", "ac_common_close_down.png", "ac_common_close_down.png", touch, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
    
    self:refreshUi()
end


function acLhljBzdlDialog:refreshUi()
    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setContentSize(CCSizeMake(G_SW, G_SH))
    self.UIBkg:setPosition(0,0)
    self.dialogLayer:addChild(self.UIBkg,3)

    local vo=acLhljBzdlVoApi:getAcVo()
    local cfg=acLhljBzdlVoApi:getCfg()

    local sx = G_SW * 0.5
    local sy = G_SH *0.5 - 60
    local lbBkg = G_addSp(self.UIBkg, ccp(sx, sy), "aclhljBzdl_dayBkg.png", {anchorCcp=ccp(0.5,0)})
    G_addLb(lbBkg, G_getC(lbBkg), getlocal("activity_sevendays_dayCount", {self.showIdx}), 22, {anchorCcp=ccp(0.5,0.5)})
    local bkg = G_addSp(self.UIBkg, ccp(sx, sy), "aclhljBzdl_rdBkg.png", {anchorCcp=ccp(0.5,1)})

    -- 道具展示
    local rdTb = FormatItem(cfg.rewardList[self.showIdx].r, true, true)
    local fx = G_getCenterSx(G_getW(bkg), 80, #rdTb, 10)
    for k,v in pairs(rdTb) do
        local tx = fx + (k - 1) * (80 + 10)
        G_addItem(bkg,self.layerNum,ccp(tx,G_getH(bkg)*0.5),80,v,{anchorCcp=ccp(0.5,0.5), touchNum=4, islhlj=true, isShowNum_lhlj=true})
    end

    -- 翻页按钮
    local function leftFun()
        self.showIdx = math.max(1, self.showIdx-1)
        self:refreshUi()
    end

    local function rightFun()
        self.showIdx = math.min(#cfg.rewardList, self.showIdx+1)
        self:refreshUi()
    end

    local leftBtn = G_addBtn(bkg, self.layerNum, ccp(80, G_getH(bkg)*0.5), "", "aclhljBzdl_arrwo.png", "aclhljBzdl_arrwo.png", leftFun, {anchorCcp=ccp(0.5, 0.5)})
    leftBtn:setVisible(self.showIdx>1)

    local rightBtn = G_addBtn(bkg, self.layerNum, ccp(G_getW(bkg)-80, G_getH(bkg)*0.5), "", "aclhljBzdl_arrwo.png", "aclhljBzdl_arrwo.png", rightFun, {anchorCcp=ccp(0.5, 0.5)})
    rightBtn:setVisible(self.showIdx<SizeOfTable(cfg.rewardList))
    rightBtn:setScaleX(-1)


    -- 购买按钮
    local function drawFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)

            if ret==true and sData.data.lhljBzdl then
                acLhljBzdlVoApi:updateData(sData.data.lhljBzdl)
                acLhljBoxVoApi:formatData(sData.data.lhljBox)
                if sData.data.lhljBzdl.reward then
                    FormatItem2(sData.data.lhljBzdl.reward, true, true)
                end
            end

            self:refreshUi()
        end
        socketHelper:lhljBzdl_getReward(2, realSwitchSubTab)
    end

    local payIdx = G_isGermony() and cfg.chargeIndex.GEM[1] or cfg.chargeIndex.CN[1]
    local function buyFun()
        local parStr=(zgmatchCfg.lhljBzdl+payIdx-1)
        local layerNum = self.layerNum
        self:closeNew()
        G_gotoPay(payIdx,parStr,layerNum)
        G_closeAllCommonDialog()
    end

    sy = sy - G_getH(bkg) - 80
    local btn
    if vo.gemNum==0 then
        local leftBuyStr=G_getMoneyName2(payIdx)
        btn = G_addBtn(self.UIBkg, self.layerNum, ccp(sx, sy), leftBuyStr, "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", buyFun, {anchorCcp=ccp(0.5, 0.5), lbTag = 111, touchNum=5})
    elseif vo.s[self.showIdx][2]>0 then
        if self.showIdx>vo.day then
            btn = G_addBtn(self.UIBkg, self.layerNum, ccp(sx, sy), getlocal("ac_zcrw_btnStr1"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", drawFun, {anchorCcp=ccp(0.5, 0.5), lbTag = 111, touchNum=5})
            btn:setEnabled(false)
        else
            btn = G_addBtn(self.UIBkg, self.layerNum, ccp(sx, sy), getlocal("daily_scene_get"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", drawFun, {anchorCcp=ccp(0.5, 0.5), lbTag = 111, touchNum=5})
        end
    else
        btn = G_addBtn(self.UIBkg, self.layerNum, ccp(sx, sy), getlocal("activity_hadReward"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", function()end, {anchorCcp=ccp(0.5, 0.5), enabled=false, lbTag = 111, touchNum=5})
    end
    local btnLb = tolua.cast(btn:getChildByTag(111),"CCLabelTTF")
    btnLb:setColor(ccc3(52,39,24))
end

function acLhljBzdlDialog:dispose()
    G_rp("public/lhljBzdl")
    self=nil
end
