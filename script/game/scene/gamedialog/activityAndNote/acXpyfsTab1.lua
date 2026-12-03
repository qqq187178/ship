acXpyfsTab1=commonDialog:new()

function acXpyfsTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acXpyfsTab1:init(layerNum,parent)
    local vo = acXpyfsVoApi:getAcVo()
    local acCfg = acXpyfsVoApi:getCfg()

    self.glow1Tb = {}
    self.glow2 = 0
    
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local bkgSp = G_addSp_noPlist(self.bgLayer, "public/acXpyfs/acXpyfsBkg.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})
    -- self.topBgSp = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-220), "acFdqgz_banner_tab1.png", {anchorCcp=ccp(0.5,1), childNum=0})

    local st, et = vo.st, vo.et
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH - 155), str, G_getLS(22,18), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center"})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-180), 3, "ac_xpyfs_tab1_info", {touchNum=6,anchorCcp=ccp(1,0.5), childNum=5})

    self:initTableView()
    return self.bgLayer
end

function acXpyfsTab1:initTableView()
    local vo = acXpyfsVoApi:getAcVo()
    local acCfg = acXpyfsVoApi:getCfg()

    self:refreshShopList()

    self.lNum = 3
    local len=math.ceil(#self.shopList/self.lNum)
    local cellH=236
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,G_SH-666), nil, CCSizeMake(G_SW, 460), callFun, callFun2, cellH, len)
    -- self.tv:setMaxDisToBottomOrTop(0)

    self:showOther()

    local item1 = FormatItem(acCfg.lowprop)[1]
    local hasNum1 = mechaGameVoApi:getItemNum(item1.key)
    local icon1 = G_addItem(self.bgLayer, self.layerNum, ccp(20, G_SH-760), 40, item1, {anchorCcp=ccp(0,0.5),touchNum=6,isShowNum=false,isNoBg=true, childNum=2})
    self.hasLb1 = G_addLb(self.bgLayer, ccp(66, G_getPy(icon1)), hasNum1, 20, {anchorCcp=ccp(0,0.5)})
    local item2 = FormatItem(acCfg.highprop)[1]
    local hasNum2 = mechaGameVoApi:getItemNum(item2.key)
    local icon2 = G_addItem(self.bgLayer, self.layerNum, ccp(460, G_getPy(icon1)), 40, item2, {anchorCcp=ccp(0,0.5),touchNum=6,isShowNum=false,isNoBg=true, childNum=2})
    self.hasLb2 = G_addLb(self.bgLayer, ccp(506, G_getPy(icon1)), hasNum2, 20, {anchorCcp=ccp(0,0.5)})

end

function acXpyfsTab1:showOther()
    if self ~= nil and self.rNode ~= nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode)

    local vo = acXpyfsVoApi:getAcVo()
    local acCfg = acXpyfsVoApi:getCfg()

    local rItem = FormatItem(acCfg.resetprop)[1]
    local function refreshShop()
        local vo = acXpyfsVoApi:getAcVo()
        if vo.a1 < rItem.num then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newTech_pNotEnought"),30)
            do return end
        end

        local function secondConfirm()
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    if sData.data.xpyfs then
                        acXpyfsVoApi:updateData(sData.data.xpyfs)
                    end
                    for i = 1, #self.shopList, 1 do
                        self.glow1Tb[i] = 1
                    end
                    self.glow2 = 0
                    self:updateUI()
                end
            end
            socketHelper:acXpyfs_refresh(realSwitchSubTab)
        end

        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("ac_hwsr_lb3",{rItem.num,rItem.name}),nil,self.layerNum+1)
    end

    local btnY= G_SH-736
    local acItem = G_addItem(self.rNode, self.layerNum, ccp(G_SW*0.5,btnY+39), 40, rItem, {anchorCcp = ccp(1,0.5),isShowNum=false,touchNum=3,isNoBg=true})
    local costLb = G_addLb(self.rNode, ccp(G_SW*0.5,btnY+39), vo.a1.."/"..rItem.num, 22,{ anchorCcp = ccp(0,0.5),childNum=5})
    if vo.a1<rItem.num then
        costLb:setColor(G_ColorRed)
    end

    local ghBtn = G_addBtn(self.rNode, self.layerNum, ccp(G_SW*0.5,btnY), getlocal("ac_hwsr_btnLb1"),"acXpyfs_changeBtn.png", "acXpyfs_changeBtn.png", refreshShop, {anchorCcp=ccp(0.5,0.5), fsize=G_getLS(22,16), lbTag=11})
    local ghLb = tolua.cast(ghBtn:getChildByTag(11),"CCLabelTTF")
    ghLb:setPositionY(G_getPy(ghLb)+3)

    -- local function gotoFun()
    --     G_closeAllCommonDialog()
    --     mainUiQuickBtn:showDailyHappy("tjlb")
    -- end
    -- local zbxBtn = G_addBtn(self.rNode, self.layerNum, ccp(G_SW-66,btnY), getlocal("activity_tjlb_title"),"acXpyfs_box.png", "acXpyfs_box.png", gotoFun, {anchorCcp=ccp(0.5,0.5), fsize=G_getLS(22,16), lbTag=11})
    -- local zbxLb = tolua.cast(zbxBtn:getChildByTag(11),"CCLabelTTF")
    -- zbxLb:setPositionY(G_getPy(zbxLb)-22)

    local function exchangeFun()
        local function showDialog()
            acXpyfsVoApi:showExchangeSD(self.layerNum+1, 1, function()
                self:updateUI()
            end)
        end
        mechaGameVoApi:requestInit(showDialog, 1)
    end
    local bkgSp = G_addSp(self.rNode, ccp(G_SW*0.5, btnY-50), "acXpyfs_boxBkg.png", {anchorCcp = ccp(0.5,1)})
    local exchangeBtn = G_addBtn(bkgSp, self.layerNum, ccp(110,6), getlocal("code_gift"),"acXpyfs_exchangeBtn.png", "acXpyfs_exchangeBtn.png", exchangeFun, {anchorCcp=ccp(0.5,0), fsize=G_getLS(22,18), lbTag=11})
    local exLb = tolua.cast(exchangeBtn:getChildByTag(11),"CCLabelTTF")
    exLb:setColor(ccc3(64,45,30))
    G_addLb(bkgSp, ccp(110,56), vo.low.."/"..acCfg.lowlim, 22,{ anchorCcp = ccp(0.5,0.5),childNum=5})

    local function showFun()
        G_showReward5(self.layerNum+1, CCSizeMake(540, 500), getlocal("mechaGame_lb_exchangePreDesc1"),acCfg.p2,getlocal("ac_jjhd_award"), 4)
    end
    local exchangeBtn = G_addBtn(bkgSp, self.layerNum, ccp(110,66), "","acXpyfs_exchangeBtn.png", "acXpyfs_exchangeBtn.png", showFun, {anchorCcp=ccp(0.5,0)})
    exchangeBtn:setScaleX(1.2)
    exchangeBtn:setScaleY(2.6)
    exchangeBtn:setOpacity(1)

    local sy = 110
    -- G_addPro(bkgSp, ccp(220, sy), "acXpyfs_pro.png", "acXpyfs_proBkg.png", 0, 1)

    AddProgramTimer(bkgSp,ccp(220+374*0.5, sy),11,12,"","acXpyfs_proBkg.png","acXpyfs_pro.png",13,1,1)
    local timerSpriteLv=tolua.cast(bkgSp:getChildByTag(11),"CCProgressTimer")
    -- progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    -- progressLb:setString("")

    local sx2 = 220+33
    local mid = (374)/#acCfg.rank
    local curProNum = vo.low or 0
    for k,v in pairs(acCfg.rank) do
        local sx = sx2 + mid * (k-1)
        local isDraw = false
        if vo.rk then
            for k2,v2 in pairs(vo.rk) do
                if v2==k then
                    isDraw=true
                end
            end
        end
        G_addSp(bkgSp, ccp(sx, sy+2), "acXpyfs_point"..(curProNum>=v.need and 1 or 2)..".png", {anchorCcp = ccp(0.5,0.5), childNum=8})
        -- local fColor = curProNum>=v.need and ccc3(251,231,126) or ccc3(145,142,137)
        G_addLb(bkgSp, ccp(sx, sy+16), v.need, 22,{ anchorCcp = ccp(0.5, 0),childNum=5})
        local sItem = FormatItem(v.reward)[1]
        if curProNum>=v.need and isDraw==false then
            G_addSp(bkgSp, ccp(sx+3, 50+19-5), "acXpyfs_select.png", {anchorCcp = ccp(0.5,0.5)})
            G_addSp(bkgSp, ccp(sx+3, 50+19-5), "acXpyfs_select.png", {anchorCcp = ccp(0.5,0.5), childNum=5, opacity=1,layerNum=self.layerNum,touchNum=5,callFun=function()
                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data then
                            if sData.data.xpyfs then
                                acXpyfsVoApi:updateData(sData.data.xpyfs)
                            end
                            if sData.data.xpyfs.reward then
                                FormatItem2(sData.data.xpyfs.reward, true, true)
                            end
                            self:updateUI()
                            G_dadian2("ac_xpyfs_pro_"..k, 1)
                        end
                    end
                    socketHelper:acXpyfs_rankreward(k, realSwitchSubTab)
            end})
        end
        G_addItem(bkgSp, self.layerNum, ccp(sx,50-5), 40, sItem, {anchorCcp = ccp(0.5,0),isShowNum=false,touchNum=3})
        if isDraw==true then
            G_addScale9Sp(bkgSp,ccp(sx, 50+20-5),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(40,40),{anchorCcp=ccp(0.5,0.5),childNum=6})
            G_addSp(bkgSp,ccp(sx, 50+20-5),"newUI_gou.png",{anchorCcp=ccp(0.5,0.5),childNum=6})
        end
        G_addLb(bkgSp, ccp(sx, 26-5), "x"..sItem.num, 20,{ anchorCcp = ccp(0.5, 0),childNum=5})

        if curProNum>v.need then
            timerSpriteLv:setPercentage((sx-220)/374*100)
        end
    end
end

function acXpyfsTab1:tvHandler(cell,idx,cellH)
    local vo = acXpyfsVoApi:getAcVo()
    local acCfg = acXpyfsVoApi:getCfg()

    local bgW,bgS = 176,26
    local startPosX = (G_SW - ((bgW + bgS) * (self.lNum - 1))) / 2
    for i = 1, 3, 1 do
        local curIdx = idx * 3 + i
        local shopInfo = self.shopList[curIdx]
        if shopInfo then
            local item = FormatItem(shopInfo.c)[1]
            local price = shopInfo.cost
            local costItem = FormatItem(acCfg.highprop)[1]
            costItem.num = price
            
            local itemBg = G_addSp(cell, ccp(startPosX, cellH/2), "acXpyfs_cardBkg.png", {anchorCcp = ccp(0.5,0.5)})

            if self.glow1Tb[curIdx] == 1 then
                G_addOneEff(itemBg, ccp(G_getW(itemBg)*0.5, G_getH(itemBg)*0.5 + 8), 9, "ac_hwsr_glow1_", {scale=0.90,childNum=5,startIdx=0,anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
                self.glow1Tb[curIdx] = 0
            end

            if (curIdx == self.glow2) then

                local scaleTo1 = CCScaleTo:create(0.2,0.9,0.9)
                local fadeTo = CCFadeTo:create(0.2,255)
                local scaleTo2=CCScaleTo:create(0.1,1,1)
                local function glow2()--全覆盖
                    local effSp = G_addOneEff(itemBg, ccp(G_getW(itemBg)*0.5, G_getH(itemBg)*0.5), 9, "ac_hwsr_glow2_", {scale=0.93,childNum=5,startIdx=0,anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE},isblend=true})
                    effSp:setScale(1.05)
                end
            
                local callFuncglow2=CCCallFunc:create(glow2)

                local carray1=CCArray:create()
                carray1:addObject(scaleTo1)
                carray1:addObject(fadeTo)
                local spa1=CCSpawn:create(carray1)

                local carray2=CCArray:create()
                carray2:addObject(spa1)
                carray2:addObject(scaleTo2)
                carray2:addObject(callFuncglow2)
                local seq1=CCSequence:create(carray2)
                itemBg:runAction(seq1)

                self.glow2 = 0
            end

            G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,136), 100, item, {anchorCcp = ccp(0.5,0.5),isShowNum=false,touchNum=3, isNoBg=true})

            local function buyItem()
                local curNum = mechaGameVoApi:getItemNum(costItem.key)
                local needNum = costItem.num
                if curNum < needNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newTech_pNotEnought"),30)
                    do return end
                end
                local curNum,maxNum=mechaVoApi:getCardNumAndMax()
                if curNum+1>maxNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xp_bagFull"),30)
                    return
                end
                local function callBack(data)
                    local isChange=true
                    for k,v in pairs(data.shop) do
                        if v.n>0 then
                            isChange=false
                        end
                    end
                    if isChange==true then
                        for i = 1, #data.shop, 1 do
                            self.glow1Tb[i] = 1
                        end
                    else
                        self.glow2 = curIdx
                    end
                    -- mechaVoApi:setPropNum(costItem.key, -needNum)
                    self:updateUI()

                    local cfg = mechaVoApi:getCardCfg(item.key)
                    G_dadian2("ac_xpyfs_buy_"..cfg.core.."_"..cfg.num, 1)
                end

                local function secondConfirm()
                    acXpyfsVoApi:buy(curIdx,callBack)
                end

                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("acYlc_lb15",{costItem.num, costItem.name}),nil,self.layerNum+1) 
            end
            local curNum = mechaGameVoApi:getItemNum(costItem.key)
            local needNum = costItem.num
            local btnStr = ""
            if shopInfo.n>0 then
                btnStr = getlocal("soldOut")
            end
            local buyBtn = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,10), btnStr, "acXpyfs_btn.png", "acXpyfs_btn.png", buyItem, {anchorCcp=ccp(0.5,0),scale=1})

            if shopInfo.n>0 then
                buyBtn:setEnabled(false)
            else
                local fColor = G_ColorWhite
                if curNum < needNum then
                    fColor = G_ColorRed
                end
                local cNumLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2+10,28), costItem.num, 22,{ anchorCcp = ccp(0.5, 0.5),fColor = fColor,childNum=5})
                local cIcon = G_addItem(cNumLb, self.layerNum, ccp(-2,G_getH(cNumLb)/2), 30, costItem, {anchorCcp = ccp(1,0.5),isShowNum=false,touchNum=0,childNum=5,isNoBg=true})
            end

            startPosX = startPosX + bgW + bgS
        end
    end
    
end

function acXpyfsTab1:refreshShopList()
    local vo = acXpyfsVoApi:getAcVo()
    local acCfg = acXpyfsVoApi:getCfg()

    self.shopList = vo.shop
end

function acXpyfsTab1:tick()

end

function acXpyfsTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    if self and self.tv then
        self:refreshShopList()
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    self:showOther()

    local vo = acXpyfsVoApi:getAcVo()
    local acCfg = acXpyfsVoApi:getCfg()
    local item1 = FormatItem(acCfg.lowprop)[1]
    local hasNum1 = mechaGameVoApi:getItemNum(item1.key)
    self.hasLb1:setString(hasNum1)
    local item2 = FormatItem(acCfg.highprop)[1]
    local hasNum2 = mechaGameVoApi:getItemNum(item2.key)
    self.hasLb2:setString(hasNum2)
end

function acXpyfsTab1:dispose()
    self.glow1Tb = {}
    self.glow2 = 0

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end