acXpgglDialog = commonDialog:new()

function acXpgglDialog:new(refreshCallFunc)
    local nc={
        
    }
    setmetatable(nc, self)

    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acXpggl/acXpgglImage")
    G_ap("public/mecha/mechaImage_cpu")
    G_ap("public/acBsky/acBsky")
    G_ap("boatImage/newUI2/newUI_iconFlicker")

    return nc
end

function acXpgglDialog:dispose()
    eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    self.overDayEventListener = nil

    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    
    self = nil
    G_rp("public/acXpggl/acXpgglImage")
    G_rp("public/mecha/mechaImage_cpu")
    G_rp("public/acBsky/acBsky")
    G_rp("boatImage/newUI2/newUI_iconFlicker")

    G_rj("public/acXpggl/xpggl_bg1.jpg")
end

function acXpgglDialog:initTableView()
    self.panelLineBg:setVisible(false)

    local function callBack()
        self:initTitle()
    end
    acXpgglVoApi:get(callBack)

    self.overDayEventListener = function ( ... )

        local function callBack()
            self:updateUI()
        end
        acXpgglVoApi:get(callBack)
   
    end
    eventDispatcher:addEventListener("overADay", self.overDayEventListener)
end

function acXpgglDialog:updateUI()
    local vo = acXpgglVoApi:getAcVo()
    local cfg = acXpgglVoApi:getCfg()
    self.coreLb:setString(getlocal("acXpggl_core"..(vo.core or 0)))
    self.proNum:setString((vo.a1) or 0)
    self.rankLb:setString(((vo.rewardPro or 0) > cfg.rank[#cfg.rank].need and cfg.rank[#cfg.rank].need or (vo.rewardPro or 0)) .. "/" .. cfg.rank[#cfg.rank].need)
    self.shopList = vo.shopList or {}
    if self and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    self.showAni2 = nil
    if acXpgglVoApi:getFreeT() > 0 then
        self.gemIcon:setVisible(false)
        self.gemLb:setAnchorPoint(ccp(0.5,0.5))
        self.gemLb:setPositionX(G_SW/2)
        self.gemLb:setString(getlocal("acXpggl_lb1",{acXpgglVoApi:getFreeT()}))
    else
        self.gemIcon:setVisible(true)
        self.gemLb:setAnchorPoint(ccp(0,0.5))
        self.gemLb:setPositionX(G_SW/2-5)
        self.gemLb:setString(cfg.reset)
    end
    self.redPoint:setVisible(acXpgglVoApi:canReward())
    if self.pBg then
        self.pBg:initWithSpriteFrameName("mecha_cpuIcon"..(vo.core or 1)..".png")
    end
end

function acXpgglDialog:initTitle()
    local vo = acXpgglVoApi:getAcVo()
    local cfg = acXpgglVoApi:getCfg()

    local vo = acXpgglVoApi:getAcVo()
    local cfg = acXpgglVoApi:getCfg()
    local bg = G_addSp_noPlist(self.bgLayer, "public/acXpggl/xpggl_bg1.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1),childNum=0})

    local paramTb = {{},{},{cfg.limit[2]},{cfg.freeshop},{}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-110), 4, "acXpggl_info", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

    local timeLabel=GetTTFLabel(activityVoApi:getActivityTimeStr(vo.st,vo.et),G_getLS(22,18))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_SH - 110))
    self.bgLayer:addChild(timeLabel,4)

    local function showInfo()
        self:showItemInfo()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(45,G_SH-890), "", "acXpggl_QM.png", "acXpggl_QM.png", showInfo, {anchorCcp=ccp(0.5,0.5)})

    local function refreshShopList()
        local function secondConfirm()
            local function callBack()
                G_dadian2("acXpggl_refresh", 1)
                self.showAni2 = true
                self:updateUI()
            end
            acXpgglVoApi:acXpgglrefresh(callBack)
        end
        if acXpgglVoApi:getFreeT() > 0 then
            secondConfirm()
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("ac_hwsr_lb3",{cfg.reset,getlocal("gem")}),nil,self.layerNum+1) 
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2,G_SH-890), getlocal("acXpggl_btn1"), "newUI_btn1.png", "newUI_btn1.png", refreshShopList, {anchorCcp=ccp(0.5,0.5)})
    self.gemLb=G_addLb(self.bgLayer, ccp(G_SW/2-5,G_SH-845), cfg.reset, 22, {anchorCcp=ccp(0,0.5), childNum=2})
    self.gemIcon=G_addSp(self.bgLayer, ccp(G_SW/2-5,G_SH-845), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=2})

    if acXpgglVoApi:getFreeT() > 0 then
        self.gemIcon:setVisible(false)
        self.gemLb:setAnchorPoint(ccp(0.5,0.5))
        self.gemLb:setPositionX(G_SW/2)
        self.gemLb:setString(getlocal("acXpggl_lb1",{acXpgglVoApi:getFreeT()}))
    else
        self.gemIcon:setVisible(true)
        self.gemLb:setAnchorPoint(ccp(0,0.5))
        self.gemLb:setPositionX(G_SW/2-5)
        self.gemLb:setString(cfg.reset)
    end

    local function selCore()
        local function callBack()
            self:updateUI()
        end
        acXpgglVoApi:showBuffSD(self.layerNum+1,callBack)
    end
    local btn1 = G_addBtn(self.bgLayer, self.layerNum, ccp(20,G_SH-165), "", "acXpggl_btn1.png", "acXpggl_btn1.png", selCore, {anchorCcp=ccp(0,0.5)})
    G_addSp(btn1, ccp(G_getW(btn1) - 3,G_getH(btn1)/2), "acXpggl_refresh.png", {anchorCcp=ccp(1,0.5),childNum=1})
    self.coreLb = G_addLb(btn1, ccp(G_getW(btn1)/2 + 10,G_getH(btn1)/2), getlocal("acXpggl_core"..(vo.core or 0)), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
    self.pBg = G_addSp(self.bgLayer, ccp(29 + (171 * 0.3)/2,G_SH-165), "mecha_cpuIcon"..(vo.core or 1)..".png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale = 0.3})
    local function addFunc()
        local waysTb = G_clone(cfg.getActive)
        table.insert(waysTb,1,"xpgglGold")
        local function closeProp()
            self:updateUI()
        end
        acXpgglVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "xpggl", waysTb,closeProp)
    end

    local proBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),addFunc)
    local rect=CCSizeMake(135,25)
    proBg:setContentSize(rect)
    proBg:setOpacity(200)
    proBg:setAnchorPoint(ccp(0.5,0.5))
    proBg:setPosition(ccp(G_SW - 90,G_SH - 165))
    proBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(proBg,1)
    self.proNum = G_addLb(proBg,ccp(G_getW(proBg)/2,G_getH(proBg)/2),((vo.a1) or 0),18,{anchorCcp = ccp(0.5,0.5)})

    local addProbtn = G_addBtn(proBg,self.layerNum,ccp(G_getW(proBg) - 10,G_getH(proBg)/2),"","newUI_plus1.png","newUI_plus1.png",addFunc,{scale = 0.6,anchorCcp = ccp(0.5,0.5),touchNum = 5})
    G_addSp(proBg, ccp(10,G_getH(proBg)/2), FormatItem(cfg.shopProp)[1].pic, {anchorCcp=ccp(0.5,0.5),childNum=1,scale = 0.35})

    local function showProReward()
        self:showProReward()
    end
    local btn2 = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-20,G_SH-890), "", "acXpggl_box.png", "acXpggl_box.png", showProReward, {anchorCcp=ccp(1,0.5)})
    self.rankLb = G_addLb(btn2, ccp(G_getW(btn2)/2 + 0,12), ((vo.rewardPro or 0) > cfg.rank[#cfg.rank].need and cfg.rank[#cfg.rank].need or (vo.rewardPro or 0)) .. "/" .. cfg.rank[#cfg.rank].need, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
    self.redPoint = G_addSp(btn2, ccp(G_getW(btn2) - 10,G_getH(btn2) - 10), "newNumBg.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
    self.redPoint:setVisible(acXpgglVoApi:canReward())

    if vo and vo.core == 0 or vo.core == nil then
        selCore()
    end

    self.shopList = vo.shopList or {}
    self.lNum = 3
    local len=math.ceil(cfg.shopnum/self.lNum)
    local cellH=285
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,G_SH-770), self.layerNum, CCSizeMake(G_SW, 560), callFun, callFun2, cellH, len, {touchNum = 0})
end

function acXpgglDialog:tvHandler(cell,idx,cellH)
    local vo = acXpgglVoApi:getAcVo()
    local cfg = acXpgglVoApi:getCfg()

    local bgW,bgS = 180,20
    local startPosX = (G_SW - ((bgW + bgS) * (self.lNum - 1))) / 2
    for i = 1, self.lNum, 1 do
        local shopCfg = self.shopList[idx * self.lNum + i]
        if shopCfg and shopCfg[4] and shopCfg[4] > 0 then
            local bgPic = "acXpggl_chipBgT1.png"
            local buyFlag = false
            if vo.buyLog and table.contains(vo.buyLog,idx * self.lNum + i) then
                bgPic = "acXpggl_chipBgT2.png"
                buyFlag = true
            end

            local chipCfg = mechaVoApi:getCardCfg(shopCfg[1])
            local itemBg = G_addSp(cell, ccp(startPosX, cellH-5), bgPic, {anchorCcp = ccp(0.5,1)})
            --四个显示      揭露号位概率，揭露品质概率，属性第一条是否揭露，第二条是否揭露，第三条是否揭露，第四条是否揭露，有程式时揭露程式概率，
            local chipQuality = (shopCfg[3][2] == 1) and chipCfg.quality or 0
            local qualityBg = G_addSp(itemBg, ccp(G_getW(itemBg)/2, G_getH(itemBg)-40), "acXpggl_chipQ"..chipQuality..".png", {anchorCcp = ccp(0.5,1)})
            if shopCfg[3][1] == 1 then
                local bgSp = LuaCCSprite:createWithSpriteFrameName("mecha_cardIconBgx.png", function ()end)
                local sp = CCSprite:createWithSpriteFrameName("mecha_cpuIcon"..(mechaCfg.chipList[shopCfg[1]].core or 1)..".png")
                sp:setPosition(getCenterPoint(bgSp))
                bgSp:addChild(sp)

                bgSp:setRotation(mechaVoApi:getCardBgRotation(chipCfg.num))
                sp:setRotation(-mechaVoApi:getCardBgRotation(chipCfg.num))

                bgSp:setAnchorPoint(ccp(0.5,0.5))
                bgSp:setPosition(getCenterPoint(qualityBg))
                qualityBg:addChild(bgSp,1)

                bgSp:setScale(0.7)
                sp:setScale(1/0.7*0.4)
            else
                G_addSp(qualityBg, getCenterPoint(qualityBg), "mecha_cpuIcon"..(mechaCfg.chipList[shopCfg[1]].core or 1)..".png", {anchorCcp = ccp(0.5,0.5),scale=0.4})
            end

            local attIdx = 1
            local attTb = mechaVoApi:formatPlanAtt(shopCfg[2])

            for k, v in pairs(attTb) do
                local attPic = "acXpggl_t4_bg_R.png"
                if shopCfg[3][2 + attIdx] == 1 then
                    local cfg = mechaVoApi:getCfg("chipAttrList")[v[6]]
                    attPic = "acXpggl_shipIcon"..(cfg.shipType)..".png"
                end
                G_addSp(itemBg, ccp(40*attIdx-5, 75), attPic, {anchorCcp = ccp(0.5,0.5),scale = 0.8})
                attIdx = attIdx + 1
            end

            local prPic,opacity = "acXpggl_pr3.png",255
            if (shopCfg[3][7] == 1) and shopCfg[5] then
                prPic = "acXpggl_pr1.png"
            elseif (shopCfg[3][7] == 1) and not shopCfg[5] then
                prPic = "acXpggl_pr2.png"
                opacity = 0
            end
            G_addSp(qualityBg, ccp(G_getW(qualityBg)/2,0), prPic, {anchorCcp = ccp(0.5,0.5),opacity = opacity})

            --shopCfg[4] 价格
            if buyFlag == true then
                G_addLb(itemBg, ccp(G_getW(itemBg)/2,23), getlocal("hasBuy"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, boldFlag=true})
            else
                local priceLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2 + 15,23), shopCfg[4], 22, {anchorCcp=ccp(0.5,0.5), childNum=3, boldFlag=true})
                G_addSp(priceLb, ccp(-2,G_getH(priceLb)/2), FormatItem(cfg.shopProp)[1].pic, {anchorCcp=ccp(1,0.5),childNum=1,scale = 0.3})
            end
            --购买按钮
            local function buy()
                local function drawFunc()
                    if buyFlag == true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hasBuy"),30)
                        do return end
                    end
                    if (vo.a1 or 0) < shopCfg[4] then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                        do return end
                    end
                    local curNum, maxNum = mechaVoApi:getCardNumAndMax()
                    if maxNum - curNum < 1 then -- 芯片数量到上限的处理
                        G_showTipsDialog(getlocal("backstage37025"))
                        do return end
                    end
                    local function reqCallBack(sData)
                        G_dadian2("acXpggl_costItem", shopCfg[4])
                        local function effCb()
                            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                                self:updateUI()
                            end
                            self:showRewardTips({sData.reward},{sData.cid})
                            self:removeBackSprite()
                        end
                        self:addBackSprite()
                        G_addOneEff(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2+18), 9, "acXpggl_ani1_", {callBack = effCb,childNum = 9,delay = 0.08, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, startIdx = 0})
                    end
                    acXpgglVoApi:draw(idx * 3 + i, reqCallBack)
                end
                drawFunc()
            end
            local buyBtn = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1), buy)
            buyBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            local rect=CCSizeMake(G_getW(itemBg),43)
            buyBtn:setContentSize(rect)
            buyBtn:setOpacity(0)
            buyBtn:setAnchorPoint(ccp(0, 0))
            buyBtn:setPosition(ccp(0,0))
            itemBg:addChild(buyBtn,1)
            --刷新动画
            if self.showAni2 == true then
                G_addOneEff(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2+18), 9, "acXpggl_ani2_", {childNum = 9,delay = 0.1, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, startIdx = 0})
            end
            startPosX = startPosX + bgW + bgS
        end
    end
    
end

-- function acXpgglDialog:refresh()
-- 	if self ~= nil and self.rNode ~= nil then
-- 		self.rNode:removeFromParentAndCleanup(true)
-- 		self.rNode = nil
-- 	end

-- 	self.rNode = CCNode:create()
-- 	self.rNode:setPosition(0,0)
-- 	self.bgLayer:addChild(self.rNode,5)

--     local vo = acXpgglVoApi:getAcVo()
--     local cfg = acXpgglVoApi:getCfg()

-- end

function acXpgglDialog:tick()
    
end

function acXpgglDialog:showItemInfo()
	if self ~= nil and self.infoNode ~= nil then
		self.infoNode:removeFromParentAndCleanup(true)
		self.infoNode = nil
	end

	self.infoNode = CCNode:create()
	self.infoNode:setPosition(0,0)
	self.bgLayer:addChild(self.infoNode,7)

    local function closeInfoMenu()
        if self ~= nil and self.infoNode ~= nil then
            self.infoNode:removeFromParentAndCleanup(true)
            self.infoNode = nil
            G_rj("public/acXpggl/xpggl_bg2.jpg")
        end
    end
    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeInfoMenu)
    backSprite:setContentSize(CCSizeMake(G_SW,G_SH))
    backSprite:setAnchorPoint(ccp(0, 0))
    backSprite:setPosition(ccp(0,0))
    backSprite:setTouchPriority(-(self.layerNum-0)*20-9)
    backSprite:setOpacity(0)
    self.infoNode:addChild(backSprite,3)

    local bg = G_addSp_noPlist(self.infoNode, "public/acXpggl/xpggl_bg2.jpg", ccp(G_SW*0.5,G_SH*0.5), {anchorCcp=ccp(0.5,0.5),childNum=0})
    G_addLb(bg, ccp(G_getW(bg)/2,-5), getlocal("ac_kxdllj_lb1"), G_getLS(20,16), {anchorCcp=ccp(0.5,1), childNum=3})

    local posY = G_getH(bg) - 18
    local bgPicTb = {"acXpggl_bg1.png","acXpggl_bg1.png","acXpggl_bg2.png","acXpggl_bg1.png"}
    for i = 1, 4, 1 do
        local titleBg = G_addSp(bg, ccp(G_getW(bg)/2,posY), "acXpggl_tBg1.png", {anchorCcp=ccp(0.5,1),childNum=1})
        G_addLb(titleBg, ccp(G_getW(titleBg)/2,G_getH(titleBg)/2), getlocal("acXpggl_itemInfo_t"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})

        local bg1 = G_addSp(bg, ccp(G_getW(bg)/2,posY - 45), bgPicTb[i], {anchorCcp=ccp(0.5,1),childNum=1})

        if i == 1 then
            local posXL,posXR = G_getW(bg1)/2 - 125,G_getW(bg1)/2 + 125

            G_addLb(bg1, ccp(posXL,G_getH(bg1)-15), getlocal("acXpggl_itemInfoL"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
            G_addLb(bg1, ccp(posXR,G_getH(bg1)-15), getlocal("acXpggl_itemInfoR"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})

            G_addSp(bg1, ccp(posXL-50,G_getH(bg1)-85), "acXpggl_T"..i.."_L1.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXL+50,G_getH(bg1)-85), "acXpggl_T"..i.."_L2.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXR,G_getH(bg1)-85), "acXpggl_T"..i.."_R1.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
        elseif i == 2 then
            local posXL,posXR = G_getW(bg1)/2 - 125,G_getW(bg1)/2 + 125

            G_addLb(bg1, ccp(posXL,G_getH(bg1)-15), getlocal("acXpggl_itemInfoL"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
            G_addLb(bg1, ccp(posXR,G_getH(bg1)-15), getlocal("acXpggl_itemInfoR"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})

            G_addSp(bg1, ccp(posXL,G_getH(bg1)-85), "acXpggl_T"..i.."_L1.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXR,G_getH(bg1)-85), "acXpggl_T"..i.."_R1.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
        elseif i == 3 then
            local posX1,posX2,posX3 = G_getW(bg1)/2 - 170,G_getW(bg1)/2,G_getW(bg1)/2 + 170

            G_addLb(bg1, ccp(posX1,G_getH(bg1)-15), getlocal("acXpggl_itemInfoA"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
            G_addLb(bg1, ccp(posX2,G_getH(bg1)-15), getlocal("acXpggl_itemInfoB"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
            G_addLb(bg1, ccp(posX3,G_getH(bg1)-15), getlocal("acXpggl_itemInfoC"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})

            G_addSp(bg1, ccp(posX1,G_getH(bg1)-85), "acXpggl_T3_1.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posX2,G_getH(bg1)-85), "acXpggl_T3_2.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posX3,G_getH(bg1)-85), "acXpggl_T3_3.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
        elseif i == 4 then
            local posXL,posXR = G_getW(bg1)/2 - 125,G_getW(bg1)/2 + 125

            G_addLb(bg1, ccp(posXL,G_getH(bg1)-15), getlocal("acXpggl_itemInfoL"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
            G_addLb(bg1, ccp(posXR,G_getH(bg1)-15), getlocal("acXpggl_itemInfoR"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})

            G_addSp(bg1, ccp(posXL - 75,G_getH(bg1)-85), "acXpggl_shipIcon1.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXL - 25,G_getH(bg1)-85), "acXpggl_shipIcon2.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXL + 25,G_getH(bg1)-85), "acXpggl_shipIcon4.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXL + 75,G_getH(bg1)-85), "acXpggl_shipIcon8.png", {anchorCcp=ccp(0.5,0.5),childNum=1})

            G_addSp(bg1, ccp(posXR - 75,G_getH(bg1)-85), "acXpggl_t4_bg_R.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXR - 25,G_getH(bg1)-85), "acXpggl_t4_bg_R.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXR + 25,G_getH(bg1)-85), "acXpggl_t4_bg_R.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
            G_addSp(bg1, ccp(posXR + 75,G_getH(bg1)-85), "acXpggl_t4_bg_R.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
        end

        posY = posY - 215
    end
end

function acXpgglDialog:showRewardTips(rData, idTb)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 12)

    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        FormatItem2(rData, true, false)
    end
    local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=165, touchNum=8, layerNum=self.layerNum, callFun=bgTouch})

    local rBg = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    local bw=G_getW(rBg)
    local bh=G_getH(rBg)

    local sx=G_SW*0.5
    local sy=bh-25
    G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(32,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10, fColor=ccc3(255, 252, 223)})

    local rNum = SizeOfTable(rData)
    local iconW=100
    local iconBeginY=bh-150
    local iconInterval=10
    local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)
    local eachLineNum = 5
    local interVertical = 10

    if rNum > 5 then
        iconW = 80
        iconInterval = 30
        iconBeginY=bh-105

        interVertical = 40
        sxIcon=G_getCenterSx(bw, iconW, 5, iconInterval)
    end

    if rNum > 15 then
        local tvY = 45
        local tvH = 260
        local tvSize = CCSizeMake(bw, tvH)
        local lineNum = math.ceil(rNum)/5
        local cellH = iconW+iconInterval
        local function tvCallBack(handler,fn,index,cel)
            if fn=="numberOfCellsInTableView" then
                return lineNum
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(bw,cellH)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for i = 1, eachLineNum, 1 do
                    local rIndex = index*eachLineNum + i

                    local rInfo = FormatItem(rData[rIndex])[1]
    
                    local uniqueKey = idTb[rIndex]

                    local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
                    showIcon:setAnchorPoint(ccp(0.5, 0.5))
                    local iconY = cellH/2
                    local numRemainder = i%eachLineNum
                    if numRemainder == 0 then
                        numRemainder = 5
                    end
                    local iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                    showIcon:setPosition(ccp(iconX, iconY))
                    showIcon:setTouchPriority(-(self.layerNum-1)*20-9)
            
                    if uniqueKey and uniqueKey ~= 0 then
                        local function showChipsDetail()
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
            
                            mechaVoApi:showCpuCardSD(self.layerNum+1, self, uniqueKey)
                        end
                        G_addScale9Sp(cell, ccp(iconX, iconY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=10, layerNum=self.layerNum, callFun=showChipsDetail})
                        -- 装配程式的标志
                        local cardVo = mechaVoApi:getCardList(uniqueKey)
                        if cardVo and cardVo.equipedPr then
                            local proCfg = mechaVoApi:getPrCfg(cardVo.equipedPr)
                            local equipFlagSp = G_addSp(cell, ccp(iconX, iconY-iconW/2), "mechaCR_proEquip"..proCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=3})
                        end
                    end
                    
                    cell:addChild(showIcon, 1)

                    -- 橙色品质的芯片需要加流光
                    local cfg = mechaVoApi:getCardCfg(rInfo.key)
                    if cfg and cfg.quality >= 4 then
                        G_addOneEff(cell, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=iconW/100, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    end
            
                    local numLb=G_addLb(cell, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded" then
            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-11)
        tv:setMaxDisToBottomOrTop(100)
        tv:setPosition(0, tvY)
        rBg:addChild(tv, 2)

        G_addScale9Sp(rBg, ccp(0, 0), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(bw, bh), {anchorCcp=ccp(0, 0), childNum=1, opacity=0, touchNum=6, layerNum=self.layerNum})

        -- 防止点穿
        local touchBlockTop=G_addScale9Sp(rBg, ccp(bw/2, tvY+tvSize.height), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=12, callFun=bgTouch})
        local touchBlockBottom=G_addScale9Sp(rBg, ccp(bw/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=12, callFun=bgTouch})
    else

        for k, v in pairs(rData) do
            local rInfo = FormatItem(v)[1]
    
            local uniqueKey = idTb[k]

            local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
            showIcon:setAnchorPoint(ccp(0.5, 0.5))
            local iconX = sxIcon+(k-1)*(iconW+iconInterval)
            local iconY = iconBeginY
            if rNum > 5 then
                local numRemainder = k%eachLineNum
                local numQuotient = math.ceil(k/eachLineNum)
                if numRemainder == 0 then
                    numRemainder = 5
                end
                iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                iconY = iconBeginY - (numQuotient - 1) * (interVertical+iconW)
            end
            showIcon:setPosition(ccp(iconX, iconY))
            showIcon:setTouchPriority(-(self.layerNum-1)*20-9)
    
            if uniqueKey and uniqueKey ~= 0 then
                local function showChipsDetail()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    mechaVoApi:showCpuCardSD(self.layerNum+1, self, uniqueKey)
                end
                G_addScale9Sp(rBg, ccp(iconX, iconY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=10, layerNum=self.layerNum, callFun=showChipsDetail})
                -- 装配程式的标志
                local cardVo = mechaVoApi:getCardList(uniqueKey)
                if cardVo and cardVo.equipedPr then
                    local proCfg = mechaVoApi:getPrCfg(cardVo.equipedPr)
                    local equipFlagSp = G_addSp(rBg, ccp(iconX, iconY-iconW/2), "mechaCR_proEquip"..proCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=3})
                end
            end
            
            rBg:addChild(showIcon, 1)

            -- 橙色品质的芯片需要加流光
            local cfg = mechaVoApi:getCardCfg(rInfo.key)
            if cfg and cfg.quality >= 4 then
                G_addOneEff(rBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=iconW/100, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
    
            local numLb=G_addLb(rBg, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
        end
    
    end

    G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
end

function acXpgglDialog:showProReward()
	if self ~= nil and self.rewardNode ~= nil then
		self.rewardNode:removeFromParentAndCleanup(true)
		self.rewardNode = nil
	end

	self.rewardNode = CCNode:create()
	self.rewardNode:setPosition(0,0)
	self.bgLayer:addChild(self.rewardNode,7)

    local bg = G_addSp(self.rewardNode, ccp(G_SW/2,G_SH/2), "acXpggl_rewardBg.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
    
    local function closeRewardMenu()
        if self ~= nil and self.rewardNode ~= nil then
            self.rewardNode:removeFromParentAndCleanup(true)
            self.rewardNode = nil
        end
        self.redPoint:setVisible(acXpgglVoApi:canReward())
        self:updateUI()
    end
    local backSprite1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeRewardMenu)
    backSprite1:setContentSize(CCSizeMake(G_SW,G_SH))
    backSprite1:setAnchorPoint(ccp(0.5, 0))
    backSprite1:setPosition(ccp(G_getW(bg)/2,G_getH(bg)))
    backSprite1:setTouchPriority(-(self.layerNum-0)*20-9)
    backSprite1:setOpacity(180)
    bg:addChild(backSprite1,-1)

    local backSprite2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeRewardMenu)
    backSprite2:setContentSize(CCSizeMake(G_SW,G_SH))
    backSprite2:setAnchorPoint(ccp(0.5, 1))
    backSprite2:setPosition(ccp(G_getW(bg)/2,0))
    backSprite2:setTouchPriority(-(self.layerNum-0)*20-9)
    backSprite2:setOpacity(180)
    bg:addChild(backSprite2,-1)

    local backSprite3 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    backSprite3:setContentSize(CCSizeMake(G_getW(bg),G_getH(bg)))
    backSprite3:setAnchorPoint(ccp(0.5, 0.5))
    backSprite3:setPosition(getCenterPoint(bg))
    backSprite3:setTouchPriority(-(self.layerNum-0)*20-4)
    backSprite3:setOpacity(180)
    bg:addChild(backSprite3,-1)

    local vo = acXpgglVoApi:getAcVo()
    local cfg = acXpgglVoApi:getCfg()

    local per = (((vo.rewardPro or 0) / cfg.rank[1].need) * (100 / #cfg.rank))
    local rFlag = 0
    for k, v in pairs(cfg.rank) do
        if cfg.rank[k + 1] then
            if (vo.rewardPro or 0) >= v.need and (vo.rewardPro or 0) < cfg.rank[k + 1].need then
                per = (100 / #cfg.rank * (k)) + ((((vo.rewardPro or 0) - v.need) / (cfg.rank[k + 1].need - v.need)) * (100 / #cfg.rank))
                rFlag = k
                break
            end
        else
            if (vo.rewardPro or 0) >= v.need then
                per = 100
                rFlag = #cfg.rank
            end
        end
    end

    local proY = G_getH(bg)/2+10
    AddProgramTimer(bg,ccp(G_getW(bg)/2-20, proY),112,12,"","acXpggl_proBg.png","acXpggl_pro.png",131,0.91,1,nil,18)
    local proBar = bg:getChildByTag(112)
    proBar=tolua.cast(proBar,"CCProgressTimer")
    proBar:setPercentage(per)

    local proW = 584 * 0.91
    local startPosX = G_getW(bg)/2 - proW/2 - 20
    for k, v in pairs(cfg.rank) do
        local rPic = (k <= rFlag) and "acXpggl_point1.png" or "acXpggl_point2.png"
        local rSp = G_addSp(bg, ccp(startPosX + k * (proW / #cfg.rank),proY), rPic, {anchorCcp=ccp(0.5,0.5), childNum=2})
        local fColor = (k <= rFlag) and ccc3(251,231,126) or ccc3(145,142,137)
        G_addLb(bg, ccp(startPosX + k * (proW / #cfg.rank),proY + 18), v.need, 20, {anchorCcp=ccp(0.5, 0), childNum=2, fColor=fColor})

        if v.reward then
            local rItem = G_addItem(bg, self.layerNum + 1, ccp(startPosX + k * (proW / #cfg.rank),proY - 18), 50, FormatItem(v.reward)[1], {anchorCcp=ccp(0.5,1), touchNum=5, isShowNum=false})
            G_addLb(bg, ccp(startPosX + k * (proW / #cfg.rank),proY - 18 - 50), "x"..FormatItem(v.reward)[1].num, 20, {anchorCcp=ccp(0.5, 1), childNum=4, fColor=nil})
        elseif v.pool then
            G_addSp(bg, ccp(startPosX + k * (proW / #cfg.rank),proY - 18), "acXpggl_"..v.pool..".png", {anchorCcp=ccp(0.5,1), childNum=2, scale = 0.5})
        end

        local rTb = vo.rewardLog or {}
        local function getReward()
            if (k <= rFlag) and not table.contains(rTb,k) then
                local function funcCallBack(data)
                    G_dadian2("acXpggl_reward"..k, 1)
                    if FormatItem(data.reward)[1] and FormatItem(data.reward)[1].type == "mecha" and FormatItem(data.reward)[1].eType == "c" then
                        self:showRewardTips({data.reward},data.cid)
                        closeRewardMenu()
                    else
                        self:showProReward()
                    end
                end
                if v.reward then
                    acXpgglVoApi:getReward(k,nil,funcCallBack)
                elseif v.pool then
                    if cfg.activeprop[v.pool] then
                        if cfg.activeprop[v.pool].pooltype == 1 then
                            acXpgglVoApi:getReward(k,nil,funcCallBack)
                        elseif cfg.activeprop[v.pool].pooltype == 2 then
                            local function callBack(data)
                                acXpgglVoApi:getReward(k,data,funcCallBack)
                            end
                            acXpgglVoApi:showSelRSD(self.layerNum + 2,callBack)
                        end
                    end
                end
            end
        end
        local function showRwd()
            if v.reward then
            elseif v.pool then
                local rdTb
                if cfg.activeprop[v.pool] then
                    if cfg.activeprop[v.pool].pool and cfg[cfg.activeprop[v.pool].pool] then
                        rdTb = {cfg[cfg.activeprop[v.pool].pool]}
                    end
                end
                G_showReward_new(self.layerNum+2, CCSizeMake(600, 650), nil, nil, {}, rdTb, getlocal("ac_ryml_tab1"), nil, nil, nil, nil, nil, nil, nil, nil, getlocal("acXpggl_lb_"..v.pool))
            end
        end
        local callFunc = ((k <= rFlag) and not (table.contains(rTb,k))) and getReward or showRwd
        local touchPriority = ((k <= rFlag) and not (table.contains(rTb,k))) and (-(self.layerNum-0)*20-6) or 999
        local spOpacity = table.contains(rTb,k) and 250 or 0
        if v.pool then
            touchPriority = (-(self.layerNum-0)*20-6)
        end

        local s9Pic = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),callFunc)
        s9Pic:setContentSize(CCSizeMake(50,50))
        s9Pic:setAnchorPoint(ccp(0.5, 1))
        s9Pic:setPosition(ccp(startPosX + k * (proW / #cfg.rank),proY - 18))
        s9Pic:setTouchPriority(touchPriority)
        s9Pic:setOpacity(spOpacity)
        bg:addChild(s9Pic,9)

        if table.contains(rTb,k) then
            G_addSp(s9Pic, getCenterPoint(s9Pic), "acXpggl_rMark.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
        elseif k <= rFlag then
            G_addSp(bg, ccp(startPosX + k * (proW / #cfg.rank),proY + 11), "acXpggl_gMark.png", {anchorCcp=ccp(0.5,1), childNum=3,scale=1.0})
        end
    end
end

function acXpgglDialog:addBackSprite()
    if self ~= nil and self.bNode ~= nil then
		self.bNode:removeFromParentAndCleanup(true)
		self.bNode = nil
	end

	self.bNode = CCNode:create()
	self.bNode:setPosition(0,0)
	self.bgLayer:addChild(self.bNode,7)

    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    backSprite:setContentSize(CCSizeMake(G_SW,G_SH))
    backSprite:setAnchorPoint(ccp(0,0))
    backSprite:setPosition(ccp(0,0))
    backSprite:setTouchPriority(-(self.layerNum-0)*20-9)
    backSprite:setOpacity(0)
    self.bNode:addChild(backSprite,1)
end

function acXpgglDialog:removeBackSprite()
    if self ~= nil and self.bNode ~= nil then
		self.bNode:removeFromParentAndCleanup(true)
		self.bNode = nil
	end
end