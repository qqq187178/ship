
acMrthlbTab1={}

function acMrthlbTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acMrthlbTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH-80-140))
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    local acKey = "mrthlb"
    if acSmdaVoApi and acSmdaVoApi:getSmdaKey(acKey) and acSmdaVoApi:isOpen(acSmdaVoApi:getSmdaKey(acKey)) == true then
        local function clickHandler()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/gamemodel/activity/acSmdaVoApi"
            acSmdaVoApi:showdScheduleSD(self.layerNum+1,acKey)
        end
        self.smdaBtnItem = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-130,G_SH>1136 and 235 or 120), nil, "ac_smda_icon.png", "ac_smda_icon.png", clickHandler, {anchorCcp=ccp(0,0), touchNum=9, childNum=20})
    end

    return self.bgLayer
end

function acMrthlbTab1:initTableView()
    self.pIsG=G_isGermony()
    self.boxBtn={}
    local vo=acMrthlbVoApi:getAcVo()

    local function clickTabBtn()
        if self.canChangeTab == true then
            self.parent:tabClick(1)
        else
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_mrthlb_lb6"),nil,200)
        end
    end
    local tabBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(35,G_getH(self.bgLayer)-230), nil, "ac_mrthlb_tabBtn.png", "ac_mrthlb_tabBtnDown.png", clickTabBtn,{touchNum=10})
    --G_addLb(tabBtn, ccp(G_getW(tabBtn)/2,G_getH(tabBtn)+2), getlocal("ac_mrthlb_btnDesc1"), G_getLS(20,14), {anchorCcp=ccp(0.5,0),fColor=ccc3(0,0,0)})
    G_addWrapLb(tabBtn, ccp(G_getW(tabBtn)-5,G_getH(tabBtn)/2+2), getlocal("ac_mrthlb_btnDesc1"), G_getLS(18,14), 100,{anchorCcp=ccp(1,0.5),fColor=ccc3(0,0,0),lbType="center"})
    G_addSp(tabBtn, ccp(10,G_getH(tabBtn)/2), "ac_mrthlb_tabBtnE.png", {anchorCcp=ccp(0,0.5),scale=1})

    -- 打包购买优化
    local tvH = G_getH(self.bgLayer)-290
    local tvY = 10
    local bgY = tvY + tvH
    local packageBgH = self:refreshPackageContent(bgY)
    tvH = tvH - packageBgH
    
    --tv容器
    self.tvW=G_SW
    self.cellH=205
    self.tvLen=#vo.acCfg.normalRewardList
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,tvY), self.layerNum, CCSizeMake(self.tvW, tvH), callFun, callFun2, self.cellH, self.tvLen)

end

-- 打包购买UI
function acMrthlbTab1:refreshPackageContent(beginY)
    local bgH = 0
    if self.packageBg and tolua.cast(self.packageBg, "LuaCCScale9Sprite") then
        self.packageBg:removeFromParentAndCleanup(true)
        self.packageBg = nil
    end
    if acMrthlbVoApi:checkPackageSwitchOpen() == true then
        local vo=acMrthlbVoApi:getAcVo()
        local packageBg = G_addSp(self.bgLayer, ccp(0, beginY - 5), "ac_mrthlb_packageBuyBg.png", {anchorCcp=ccp(0, 1), layerNum=self.layerNum, touchNum=4})
        -- 文字
        local descLb1 = G_addLb(packageBg, ccp(G_getLS(30, 20), G_getH(packageBg)/2 + 3), getlocal("ac_mrthlbPackage_lbDesc1"), G_getLS(24, 20), {anchorCcp=ccp(0, 0)})
        -- 文字 fColor=G_PropertyColor23
        local descLb2 = G_addLb(packageBg, ccp(G_getLS(135, 80), G_getH(packageBg)/2 - 3), getlocal("ac_mrthlbPackage_lbDesc2"), G_getLS(28, 26), {anchorCcp=ccp(0, 1)})

        -- 购买按钮
        local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
        local moneyNum=RMBTb[vo.acCfg.totalPCN].rmb
        if self.pIsG == true then
            moneyNum=G_getMoney_new(vo.acCfg.totalPGER)
        end
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
    
        local function packageBuyFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self:packageBuy()
        end
        local btnPic1, btnPic2 = "newUI_btn2.png", "newUI_btn2.png"
        local btnStr = moneyNum..mType
        local hasBought = acMrthlbVoApi:checkHasPackageBought()
        local canPackage = acMrthlbVoApi:checkCanPackageBuy()
        if hasBought == true then
            btnStr = getlocal("hasBuy")
        end
        local btnPurchase, btnPurchaseMenu = G_addBtn(packageBg, self.layerNum, ccp(G_getW(packageBg) - 10, 5), btnStr, btnPic1, btnPic2, packageBuyFunc, {anchorCcp=ccp(1, 0), touchNum=5})
        btnPurchase:setEnabled(hasBought ~= true)

        -- 原价lb
        local totalPriceOld = self:getOldPriceTotal()
        local priceLb = G_addLb(packageBg, ccp(btnPurchaseMenu:getPositionX() - G_getW(btnPurchase)/2, btnPurchaseMenu:getPositionY() + G_getH(btnPurchase) + 5), totalPriceOld..mType, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=1})
        local redLine = G_addSp(packageBg, ccp(priceLb:getPositionX(), priceLb:getPositionY() + G_getH(priceLb)/2), "redline.jpg", {anchorCcp=ccp(0.5,0.5), scaleX=G_getW(priceLb)/4, childNum=2})
        redLine:setRotation(10)
        
        bgH = G_getH(packageBg) + 10
        self.packageBg = packageBg
    end
    return bgH
end

-- 打包购买
function acMrthlbTab1:packageBuy()
    local vo=acMrthlbVoApi:getAcVo()
    if acMrthlbVoApi:checkHasPackageBought() == true then -- 打包买完了
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_mrthlbPackage_buyTips1"),28)
        do return end
    elseif acMrthlbVoApi:checkCanPackageBuy() == false then -- 单独买了任意礼包
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_mrthlbPackage_buyTips2"),28)
        do return end
    else
        -- 999不能用啦，打包购买的时候这个占上了！！！！
        local parStr=(zgmatchCfg.mrthlb+vo.acCfg.totalPCN-1).."_999"
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.mrthlb then
                    G_closeAllCommonDialog()
                end
            end
            ----- 直购测试接口 --------
            socketHelper:mrthlb_zgTest(999,callBack,1)
            do return end
        end
        if self.pIsG == true then
            parStr=(zgmatchCfg.mrthlb+vo.acCfg.totalPGER-1).."_999"
            G_goZeroPay(vo.acCfg.totalPGER,parStr,self.layerNum)
        else
            vipVoApi:gotoRecharge_forZeroPay(vo.acCfg.totalPCN, parStr)
        end
        G_closeAllCommonDialog()
        G_closeAllSmallDialog()
    end
end

-- 所有单个礼包的总价值
function acMrthlbTab1:getOldPriceTotal()
    local price = 0    
    local vo=acMrthlbVoApi:getAcVo()
    local normalRewardList = vo.acCfg.normalRewardList
    local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    for i = 1, #normalRewardList, 1 do
        local moneyNum=RMBTb[normalRewardList[i].purchaseCN].rmb
        if self.pIsG == true then
            moneyNum=G_getMoney_new(normalRewardList[i].purchaseGER)
        end
        price = price + moneyNum
    end
    return price
end 

function acMrthlbTab1:tick()
    if G_isNull(self.bgLayer) == true then
        do return end
    end
    local acKey = "mrthlb"
    if acSmdaVoApi and G_isNull(self.smdaBtnItem) == false then
        if acSmdaVoApi:getSmdaKey(acKey) and acSmdaVoApi:isOpen(acSmdaVoApi:getSmdaKey(acKey)) == false then
            self.smdaBtnItem:removeFromParentAndCleanup(true)
            self.smdaBtnItem = nil
            do return end
        end
        if acSmdaVoApi:getSmdaKey(acKey) and acSmdaVoApi:canReward(acSmdaVoApi:getSmdaKey(acKey)) == true then
            if self.smdaEffect == nil then
                self.smdaEffect = CCSprite:createWithSpriteFrameName("ac_mrthlb_fboxBg.png")
                self.smdaEffect:setAnchorPoint(ccp(0.5,0.5))
                self.smdaEffect:setPosition(getCenterPoint(self.smdaBtnItem))
                self.smdaBtnItem:addChild(self.smdaEffect, -1)
                self.smdaEffect:setScale(0.65)
                local acRotate = CCRotateBy:create(1,90)
                local acForever = CCRepeatForever:create(acRotate)
                self.smdaEffect:runAction(acForever)
            end
        else
            if self.smdaEffect and G_isNull(self.smdaEffect) == false then
                self.smdaEffect:stopAllActions()
                self.smdaEffect:removeFromParentAndCleanup(true)
                self.smdaEffect = nil
            end
        end
    end
end

function acMrthlbTab1:tvHandler(cell,idx,cellH)
    local vo=acMrthlbVoApi:getAcVo()

    local setKey = "mrthlb_box_"..tostring(playerVoApi:getUid()).."_"..tostring(idx)

    self.canChangeTab = true
    for k, v in pairs(vo.record) do
        if v == 1 then
            self.canChangeTab = false
        end
    end

    local cellBkg = G_addSp(cell, ccp(G_SW/2,0), "ac_mrthlb_tab1Bkg.png", {anchorCcp=ccp(0.5,0)})
    local getItemLb = G_addLb(cellBkg, ccp(200,130), getlocal("ac_mrthlb_lb1"), G_getLS(22,16), {fColor=G_PropertyColor23})
    local goldPic,num1,num2,num3,num4
    goldPic = G_addSp(cellBkg, ccp(200+G_getW(getItemLb),getItemLb:getPositionY()), "IconGold.png", {anchorCcp=ccp(0,0.5)})
    num1 = G_addSp(cellBkg, ccp(200+G_getW(getItemLb)+G_getW(goldPic),getItemLb:getPositionY()), "ac_nqct_num_"..string.sub(tostring(vo.acCfg.normalRewardList[idx+1].propPrice),1,1)..".png", {anchorCcp=ccp(0,0.5)})
    num2 = G_addSp(cellBkg, ccp(200+G_getW(getItemLb)+G_getW(goldPic)+G_getW(num1),getItemLb:getPositionY()), "ac_nqct_num_"..string.sub(tostring(vo.acCfg.normalRewardList[idx+1].propPrice),2,2)..".png", {anchorCcp=ccp(0,0.5)})
    num3 = G_addSp(cellBkg, ccp(200+G_getW(getItemLb)+G_getW(goldPic)+G_getW(num1)+G_getW(num2),getItemLb:getPositionY()), "ac_nqct_num_"..string.sub(tostring(vo.acCfg.normalRewardList[idx+1].propPrice),3,3)..".png", {anchorCcp=ccp(0,0.5)})
    if #tostring(vo.acCfg.normalRewardList[idx+1].propPrice) == 3 then
        G_addLb(cellBkg, ccp(200+G_getW(getItemLb)+G_getW(goldPic)+G_getW(num1)+G_getW(num2)+G_getW(num3)+5,getItemLb:getPositionY()), getlocal("ac_mrthlb_lb2"), G_getLS(22,16), {fColor=G_PropertyColor23})
    else
        num4 = G_addSp(cellBkg, ccp(200+G_getW(getItemLb)+G_getW(goldPic)+G_getW(num1)+G_getW(num2)+G_getW(num3),getItemLb:getPositionY()), "ac_nqct_num_"..string.sub(tostring(vo.acCfg.normalRewardList[idx+1].propPrice),4,4)..".png", {anchorCcp=ccp(0,0.5)})
        G_addLb(cellBkg, ccp(200+G_getW(getItemLb)+G_getW(goldPic)+G_getW(num1)+G_getW(num2)+G_getW(num3)+G_getW(num4)+5,getItemLb:getPositionY()), getlocal("ac_mrthlb_lb2"), G_getLS(22,16), {fColor=G_PropertyColor23})
    end
    
    local getVPLb = G_addLb(cellBkg, ccp(200,170), getlocal("ac_jzzz_lb14"), G_getLS(20,14), {})
    local VPPic = G_addSp(cellBkg, ccp(200+G_getW(getVPLb),getVPLb:getPositionY()), "vipPoint.png", {anchorCcp=ccp(0,0.5),scale=0.5})
    local vipPointNum = self.pIsG and vo.acCfg.normalRewardList[idx+1].vipGem or vo.acCfg.normalRewardList[idx+1].vipCN
    G_addLb(cellBkg, ccp(200+G_getW(getVPLb)+G_getW(VPPic)/2,getVPLb:getPositionY()), vipPointNum, G_getLS(20,14), {})
    --显示宝箱部分内容
    local rewardItem = G_clone(vo.acCfg.normalRewardList[idx+1].r)
    for k, v in pairs(rewardItem) do
        if k == "p" then
            for m, n in pairs(v) do
                if n.p6269 ~= nil then
                    if vo.selectIndex ~= 0 then
                        n.p6269 = 0
                    end
                end
            end
        end
    end
    if vo.selectIndex ~= 0 then
        if vo.record[idx+1] ~= 2 then
            table.insert(rewardItem.p,vo.acCfg.mainRewardList[vo.selectIndex].boxid.p[1])
        else
            local tanksStr=CCUserDefault:sharedUserDefault():getStringForKey(setKey)--setKey
            if tanksStr == "" then
                table.insert(rewardItem.p,vo.acCfg.mainRewardList[vo.selectIndex].boxid.p[1])
            else
                table.insert(rewardItem.p,vo.acCfg.mainRewardList[tonumber(tanksStr)].boxid.p[1])
            end
            --table.insert(rewardItem.p,vo.acCfg.mainRewardList[tonumber(tanksStr)].boxid.p[1])
        end
    end
    G_addRewardListTableView(cellBkg,CCSizeMake(410,90),ccp(200,15),self.layerNum,FormatItem(rewardItem,false,true),{isShowFDJ=true,isShowNum=true,cellWidth=90,itemSpace=10})

    local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    local moneyNum=RMBTb[vo.acCfg.normalRewardList[idx+1].purchaseCN].rmb
    if self.pIsG == true then
        moneyNum=G_getMoney_new(vo.acCfg.normalRewardList[idx+1].purchaseGER)
    end
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]

    local function boxFun()
        if vo.record[idx+1] == 0 then
            local parStr=(zgmatchCfg.mrthlb+vo.acCfg.normalRewardList[idx+1].purchaseCN-1).."_"..(idx+1)
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.mrthlb then
                        G_closeAllCommonDialog()
                    end
                end
                ----- 直购测试接口 --------
                socketHelper:mrthlb_zgTest(idx+1,callBack)
                return
            end
            if self.pIsG == true then
                parStr=(zgmatchCfg.mrthlb+vo.acCfg.normalRewardList[idx+1].purchaseGER-1).."_"..(idx+1)
                G_goZeroPay(vo.acCfg.normalRewardList[idx+1].purchaseGER,parStr,self.layerNum)
            else
                vipVoApi:gotoRecharge_forZeroPay(vo.acCfg.normalRewardList[idx+1].purchaseCN, parStr)
            end
            G_closeAllCommonDialog()
        elseif vo.record[idx+1] == 1 then
            self.boxBtn[idx]:setEnabled(false)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.mrthlb then
                    if sData.data.mrthlb.rewards then
                        FormatItem2(sData.data.mrthlb.rewards,true,true)
                        G_dadian2("ac_mrthlb_box_"..vo.selectIndex.."_"..(idx+1),1)
                        CCUserDefault:sharedUserDefault():setStringForKey(setKey,vo.selectIndex)
                        CCUserDefault:sharedUserDefault():flush()
                    end
                    acMrthlbVoApi:refresh(sData)
                    self.parent:update()
                end
            end
            socketHelper:mrthlb_getReward(idx+1,realSwitchSubTab)
        end
    end
    local rBox = G_addSp(cellBkg, ccp(20,G_getH(cellBkg)/2+25), "ac_mrthlb_box"..(idx+1).."_"..vo.record[idx+1]..".png", {anchorCcp=ccp(0,0.5),scale=0.8})
    local btnPic = "ac_mrthlb_tab1Btn0.png"
    local btnEnable = true
    local btnLb = moneyNum..mType
    if vo.record[idx+1] == 1 then
        btnPic = "ac_mrthlb_tab1Btn1.png"
        btnLb = getlocal("canReward")
    elseif vo.record[idx+1] == 2 then
        btnEnable = false
        btnLb = getlocal("activity_hadReward")
    end
    self.boxBtn[idx] = G_addBtn(rBox, self.layerNum, ccp(G_getW(rBox)/2,10), btnLb, btnPic, btnPic, boxFun, {anchorCcp=ccp(0.5,1),enabled=btnEnable,scale=1/0.8})
end

function acMrthlbTab1:updateUI()
    local vo = acMrthlbVoApi:getAcVo()
    if vo ~= nil then
        if self ~= nil and self.tv ~= nil then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acMrthlbTab1:dispose()
    if self.bgLayer and G_isNull(self.bgLayer)==false then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer=nil
    self=nil
end
