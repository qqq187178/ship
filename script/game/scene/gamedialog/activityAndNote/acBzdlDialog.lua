
acBzdlDialog=commonDialog:new()

function acBzdlDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/acBzdl/acBzdl")
    G_ap("public/acBzdl/acBzdlBkg")
    G_ap("public/yellowFlicker",1)
    G_ap("public/purpleFlicker",1)
    G_ap("public/blueFilcker",1)
    require "luascript/script/componet/tankInfoDialog"
    G_ap("public/heroMinister",1)
    G_ap("public/heroMinisterIcon2",1)
    G_ap("public/heroMinisterIcon3",1)
    G_ap("public/heroMinisterIcon4",1)
    G_ap("public/heroMinisterIcon5",1)
    G_ap("public/heroMinisterIcon6",1)
    G_ap("public/heroministerEff1",1)
    G_ap("public/heroministerEff2",1)
    G_ap("public/heroministerEff3",1)

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acBzdlDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.bzdl then
            acBzdlVoApi:updateData(sData.data.bzdl)
            
            self:initForbigLayer()
            self:initTitle()
        end
    end
    socketHelper:bzdl_refresh(realSwitchSubTab)
end

function acBzdlDialog:initForbigLayer()
    local function touch()
        self:close()
    end
    self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
    self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.forbidLayer:setContentSize(G_VisibleSize)
    --self.forbidLayer:setOpacity(10)
    self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.forbidLayer);

    local function nilfun()
    end
    local iBkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_bzdl_bgLayer.png",CCRect(100, 100, 10, 10),nilfun)
    iBkg:setTouchPriority(-(self.layerNum-1)*20-3)
    iBkg:setContentSize(CCSizeMake(540, 830))
    iBkg:setAnchorPoint(ccp(0.5,0))
    iBkg:setPosition(ccp(G_getW(self.bgLayer)/2,0))
    self.bgLayer:addChild(iBkg);
end

function acBzdlDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setVisible(false)

    local vo=acBzdlVoApi:getAcVo()
    local cfg=acBzdlVoApi:getCfg()
    self.showIdx = vo.day

    local fontSize = 35
    if G_getCurChoseLanguage()=="fr" then
        fontSize = 34
    end
    G_addWrapLb(self.bgLayer, ccp(5,700), getlocal("ac_bzdl_lb1"), G_getLS(50,fontSize), 290,{anchorCcp=ccp(0,0),fColor=G_orangeBtnColor})
    local textBg = G_addScale9Sp(self.bgLayer, ccp(0,695), "ac_bzdl_textBg.png", CCRect(100, 29, 1, 1), CCSizeMake(540, 65), {anchorCcp=ccp(0,1),childNum=1}) --275*65
    textBg:setOpacity(255*0.85)
    G_addWrapLb(textBg, ccp(G_getW(textBg)/2+3,G_getH(textBg)/2), getlocal("ac_bzdl_lb2",{#cfg.rewardList}), G_getLS(20,16), 500, {anchorCcp=ccp(0.5,0.5),childNum=5})
    
    self:refreshUI()
end

function acBzdlDialog:refreshUI()
    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg)

    local vo = acBzdlVoApi:getAcVo()
    local cfg = acBzdlVoApi:getCfg()
    local rewardTb = FormatItem(cfg.rewardList[self.showIdx].r,nil,true)
    local charged = false
    if vo.gemNum >= cfg.chargeGems then
        charged = true
    end
    
    local bkg = G_addSp(self.UIBkg, ccp(G_getW(self.bgLayer)/2,0), "ac_bzdl_bgType"..cfg.rewardList[self.showIdx].type..".png", {anchorCcp=ccp(0.5,0)})

    for i = 1, #cfg.rewardList, 1 do
        local function clickTabBtn()
            self.showIdx = i
            self:updateUI()
        end
        local tabBI = GetButtonItem("ac_bzdl_dayTab.png","ac_bzdl_dayTabDown.png","ac_bzdl_dayTabDown.png",clickTabBtn,menuItemTag,menuLabelText,labelsize,lbTag,labelType,flipX,flipY,true)
        local tabBtn=CCMenu:createWithItem(tabBI)
        tabBtn:setAnchorPoint(ccp(0,1))
        tabBtn:setPosition(ccp(65+(i-1)*100,575))
        tabBtn:setTouchPriority(-(self.layerNum-1)*20-15)
        bkg:addChild(tabBtn)
        G_addLb(tabBI, ccp(G_getW(tabBI)/2,G_getH(tabBI)), getlocal("ac_bzdl_lb3"), G_getLS(20,20), {anchorCcp=ccp(0.5,1)})
        G_addLb(tabBI, ccp(G_getW(tabBI)/2,5), i, 50, {anchorCcp=ccp(0.5,0)})
        if i == self.showIdx then
            tabBI:setEnabled(false)
        end
    end

    self.itemNode = CCNode:create()
    self.itemNode:setPosition(0,0)
    self.UIBkg:addChild(self.itemNode,9)
    local curSel = vo.s[self.showIdx][1]
    if cfg.rewardList[self.showIdx].type == 1 then
        local fleetTb = {}
        local fleetPicTb = {}
        local clickBoxPic = {}
        local fadeOutDis = 700
        local posTab = {ccp(G_getW(self.bgLayer)/2-fadeOutDis,400),ccp(G_getW(self.bgLayer)/2,400),ccp(G_getW(self.bgLayer)/2+fadeOutDis,400)}
        for k, v in pairs(rewardTb) do
            if v.type == "o" then
                local function showFleetInfo()
                    tankInfoDialog:create(self.UIBkg,v.id,self.layerNum+1, true)
                end
                table.insert(fleetTb,v.id)
                fleetPicTb[k] = G_addSp(self.UIBkg, ccp(9999,9999), self:getBoatBigPic(v.id), {anchorCcp=ccp(0.5,0.5),opacity=0,layerNum=self.layerNum,touchNum=5,callFun=showFleetInfo})
            end
        end
        fleetPicTb[curSel]:setPosition(posTab[2])
        fleetPicTb[curSel]:setOpacity(255)

        local function refreshCheckBox()
            for k, v in pairs(clickBoxPic) do
                if k == curSel then
                    v:setVisible(true)
                else
                    v:setVisible(false)
                end
            end
        end
        local function moveTank(idxA,idxB)--移动船图片的动画
            if idxA<idxB then
                fleetPicTb[idxB]:setPosition(posTab[3])
                fleetPicTb[idxB]:setOpacity(0)
            elseif idxA>idxB then
                fleetPicTb[idxB]:setPosition(posTab[1])
                fleetPicTb[idxB]:setOpacity(0)
            else
                return
            end
            local animaTime = 0.3
            local moveIn=CCMoveTo:create(animaTime,posTab[2])
            local moveLeft=CCMoveTo:create(animaTime,posTab[1])
            local moveRight=CCMoveTo:create(animaTime,posTab[3])
            local fadeOut=CCFadeOut:create(animaTime-0.1)
            local fadeIn=CCFadeIn:create(animaTime-0.1)
            if idxA<idxB then--左移
                local seqA=CCSpawn:createWithTwoActions(moveLeft,fadeOut)
                local seqB=CCSpawn:createWithTwoActions(moveIn,fadeIn)
                fleetPicTb[idxB]:runAction(seqB)
                fleetPicTb[idxA]:runAction(seqA)
            else--右移
                local seqA=CCSpawn:createWithTwoActions(moveRight,fadeOut)
                local seqB=CCSpawn:createWithTwoActions(moveIn,fadeIn)
                fleetPicTb[idxB]:runAction(seqB)
                fleetPicTb[idxA]:runAction(seqA)
            end
        end
        local function clickBox(tag)
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            local oldSel = curSel
            curSel = tag - 3000
            refreshCheckBox()
            moveTank(oldSel,curSel)
        end
        local function nilFun()
        end
        for k, v in pairs(rewardTb) do
            local itemBg = G_addSp(self.itemNode, ccp((k-1)*90,0), "ac_bzdl_itemBkg.png", {anchorCcp=ccp(0,0.5)})
            G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), nil, "ac_bzdl_itemBkg.png", "ac_bzdl_itemBkg.png", clickBox, {anchorCcp=ccp(0.5,0.5),tag=3000+k,touchNum=6})
            G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), 78, v, {anchorCcp=ccp(0.5,0.5),isShowTip=false,isShowNum=true})
            -- clickBoxPic[k] = G_addSp(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), "ac_bzdl_sel1.png", {anchorCcp=ccp(0.5,0.5)})
            clickBoxPic[k]=LuaCCScale9Sprite:createWithSpriteFrameName("ac_bzdl_sel2.png",CCRect(20, 20, 2, 2),nilFun)
            clickBoxPic[k]:setTouchPriority(-(self.layerNum-1)*20-2)
            clickBoxPic[k]:setContentSize(CCSizeMake(100,100))
            clickBoxPic[k]:setAnchorPoint(ccp(0.5,0.5))
            clickBoxPic[k]:setPosition(ccp(G_getW(itemBg)/2,G_getH(itemBg)/2))
            itemBg:addChild(clickBoxPic[k]);
        end
        G_addWrapLb(self.itemNode, ccp((90*#rewardTb-10)/2,-62), getlocal("ac_bzdl_lb4"), G_getLS(20,14), 550,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        self.itemNode:setPosition(ccp((G_getW(self.bgLayer)-90*#rewardTb+10)/2,170))
        refreshCheckBox()
    else
        for k, v in pairs(rewardTb) do
            local itemBg = G_addSp(self.itemNode, ccp((k-1)*90,0), "ac_bzdl_itemBkg.png", {anchorCcp=ccp(0,0.5)})
            local bItem = G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), 78, v, {anchorCcp=ccp(0.5,0.5),touchNum=4,isShowNum=true})
            if v.isflash then
                G_addRectFlicker2(bItem,1.4,1.4,v.isflash,nil,ccp(55,55))
            end
        end
        G_addWrapLb(self.itemNode, ccp((90*#rewardTb-10)/2,-62), getlocal("ac_bzdl_lb5"), G_getLS(20,14), 550,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        self.itemNode:setPosition(ccp((G_getW(self.bgLayer)-90*#rewardTb+10)/2,170))
    end

    local function btnFun()
        if charged == true then
            self.rBtn:setEnabled(false)
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.bzdl then
                    acBzdlVoApi:updateData(sData.data.bzdl)
                    FormatItem2(sData.data.bzdl.reward, true, true)
                    G_dadian2("ac_bzdl_"..vo.day,1)
                    self:updateUI()
                end
            end
            socketHelper:bzdl_getReward(curSel,realSwitchSubTab)
        else
            self:close()
            vipVoApi:showRechargeDialog(self.layerNum)
        end
    end
    local btnStr = getlocal("activity_bindcontinueRecharge_recharge")
    local btnEnable = true
    if charged == true then
        btnStr = getlocal("newGiftsReward")
        if (vo.s[self.showIdx][2] == 0) then
            btnEnable = false
            btnStr = getlocal("activity_hadReward")
        elseif self.showIdx > vo.day then
            btnEnable = false
            btnStr = getlocal("ac_zcrw_btnStr1")
        end
    end
    self.rBtn = G_addBtn(self.UIBkg, self.layerNum, ccp(G_getW(self.bgLayer)/2,20), btnStr, "ac_bzdl_cBtn.png", "ac_bzdl_cBtnDown.png", btnFun, {anchorCcp=ccp(0.5,0),touchNum=6,enabled=btnEnable})

end

function acBzdlDialog:getBoatBigPic(name)
    local fleetCfg = tankCfg[name]
    return fleetCfg.iconBig
end

function acBzdlDialog:hideMainUI()
    
end

function acBzdlDialog:updateUI()
    local vo = acBzdlVoApi:getAcVo()
    if vo ~= nil or true then
        if acBzdlDialog:checkCanRefresh() == true then
            self:refreshUI()
        end
    end
end

function acBzdlDialog:dispose()
    G_rp("public/acBzdl/acBzdl")
    G_rp("public/acBzdl/acBzdlBkg")
    G_rp("public/yellowFlicker",1)
    G_rp("public/purpleFlicker",1)
    G_rp("public/blueFilcker",1)
    G_rp("public/heroMinister",1,true)
    G_rp("public/heroMinisterIcon2",1,true)
    G_rp("public/heroMinisterIcon3",1,true)
    G_rp("public/heroMinisterIcon4",1,true)
    G_rp("public/heroMinisterIcon5",1,true)
    G_rp("public/heroMinisterIcon6",1,true)
    G_rp("public/heroministerEff1",1,true)
    G_rp("public/heroministerEff2",1,true)
    G_rp("public/heroministerEff3",1,true)

    self=nil
end
