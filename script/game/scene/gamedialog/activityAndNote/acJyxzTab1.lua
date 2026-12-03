-- 军营箱子 买礼包页签
acJyxzTab1=commonDialog:new()

function acJyxzTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.selectGiftIdx = 1



    return nc
end


function acJyxzTab1:dispose()
    G_rj("public/acJyxz/ac_jyxz_tab1Bg.jpg")


    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acJyxzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acJyxzTab1:initTableView()
    -- 底图
    G_addSp_noPlist(self.bgLayer, "public/acJyxz/ac_jyxz_tab1Bg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})

    local sy=G_SH-185
    local fontSize = G_getLS(20, 18)
    local giftCfg = acJyxzVoApi:getGiftCfg(self.selectGiftIdx)
    self.eachLineNum = 3

    -- 活动时间
    local timeStr1 = ""
    local vo=acJyxzVoApi:getAcVo()
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	end

    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})

    -- banner
    local topBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-200), "ac_jyxz_topBg.png", {anchorCcp=ccp(0.5, 1), childNum=5})
    -- i
    G_addInfoBtn(topBg, self.layerNum, ccp(G_getW(topBg) - 31, G_getH(topBg)-40), 4, "ac_jyxz_info", {childNum=1, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {}, acJyxzVoApi:getAcCfg("mark")}})
    self.topBg = topBg

    -- 家具展示
    local furnTb = acJyxzVoApi:getAcCfg("furniture")
    for i = 1, #furnTb, 1 do
        local iconX = 47 + (i-1)%5*75 + (i > 5 and 38 or 0)
        local iconY = (i > 5) and (G_getH(topBg) - 132) or (G_getH(topBg) - 62)
        local furnBg = G_addSp(topBg, ccp(iconX, iconY), "ac_jyxz_furnIconBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.7, noTouch=true})
        G_addSp(furnBg, getCenterPoint(furnBg), "ac_jyxz_furn"..i..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
    end

    -- 前往按钮
    local btnY = 58
    local function jumpFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 军旅宿舍跳转
        G_goToDialog("jl",self.layerNum+1,true)
    end

    local btnJump, menuJumo = G_addBtn(self.topBg,self.layerNum,ccp(G_getW(topBg)-89, btnY),getlocal("activity_heartOfIron_goto"),"newUI_btn5.png","newUI_btn5.png",jumpFunc,{anchorCcp=ccp(0.5,0.5), scale=0.8, fsize=G_getLS(20,18)/0.8})

    -- 一行描述
    local topDesc1 = G_addWrapLb(self.topBg, ccp(405, G_getH(topBg) - 42), getlocal("ac_jyxz_dropDesc1"), G_getLS(18,16), 168, {anchorCcp=ccp(0, 1),lbType="left", childNum=2, fColor=G_subTitleColor})
    local topDesc2 = G_addWrapLb(self.topBg, ccp(topDesc1:getPositionX()+35, topDesc1:getPositionY() - G_getH(topDesc1) - 5), getlocal("ac_jyxz_dropDesc2"), G_getLS(18,16), 168, {anchorCcp=ccp(0, 1),lbType="left", childNum=2, fColor=G_subTitleColor})
    -- 礼包购买部分
    self.topH = 180
    self.topBoxY = self.topBg:getPositionY() - G_getH(self.topBg) - 125
    self:addSwitchBox()

    -- 奖励背景图
    self.iconH = 80
    self.iconInterval = 15
    local rBg = G_addSp(self.bgLayer, ccp(G_SW/2, self.topBg:getPositionY() - G_getH(self.topBg) - G_is5x(223, 145)), "ac_jyxz_rBg.png", {anchorCcp=ccp(0.5, 1), childNum=2})
    self.rBg = rBg
    local titleY = G_getH(rBg) - 43
    local botH = G_getH(rBg) - 60

    self.tvY = 38
    self.tvH = 180

    -- 必定获得奖励
    self.iconLX = 110
    G_addLb(rBg, ccp(self.iconLX, titleY), getlocal("ac_qhpd_lb1"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=2})
    self:addFixedReward()

    -- 随机获得奖励
    local rightRShowW = 290
    local titleRX = 340
    G_addLb(rBg, ccp(titleRX, titleY), getlocal("ac_xrdz_random"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=2})


    local randomRTb = {}
    -- 没有随机奖励的提示
    self.noRewardLb = G_addLb(rBg, ccp(titleRX, self.tvY+self.tvH/2), getlocal("alliance_info_content"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    if not(giftCfg.pool)  then
        self.noRewardLb:setVisible(true)
    else
        self.noRewardLb:setVisible(false)

        local randomRCfg = acJyxzVoApi:getAcCfg(giftCfg.pool)
        randomRTb = FormatItem(randomRCfg, nil, true)
    end

    self.cellH=math.ceil(#randomRTb/self.eachLineNum)*(self.iconH+self.iconInterval)
    self.tvW=rightRShowW
    self.tvLen=1

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local function getCellHFun()
        return self.cellH or self.tvH
    end
    self.rTv = G_addTv(self.rBg, ccp(195, self.tvY), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.cellH, self.tvLen, {getCellHFun=getCellHFun})
    self.rTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)

end

function acJyxzTab1:tvHandler(cell,idx,cellH)
    local giftCfg = acJyxzVoApi:getGiftCfg(self.selectGiftIdx)
    local randomRTb = {}
    if giftCfg.pool then
        local randomRCfg = acJyxzVoApi:getAcCfg(giftCfg.pool)
        randomRTb = FormatItem(randomRCfg, nil, true)
    end

    local beginX = (self.tvW - (self.iconH*self.eachLineNum) - (self.iconInterval*(self.eachLineNum-1)))/2 + self.iconH/2
    for k,v in pairs(randomRTb) do -- 随机奖励图标
        local x=(k-1)%self.eachLineNum
        local y=math.ceil(k/self.eachLineNum)-1

        local pos=ccp(beginX+x*(self.iconH+self.iconInterval), self.cellH-y*(self.iconH+self.iconInterval)-self.iconH/2)


        local icon,iconScale = G_getItemIcon(v,self.iconH,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(pos)
        cell:addChild(icon, 1)

        if v.type=="p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
        end

        local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(ccp(icon:getPositionX()+self.iconH/2-5, icon:getPositionY()-self.iconH/2+5))
        cell:addChild(numLabel, 2)
    end
end

function acJyxzTab1:addFixedReward()
    if self.fixedRNode and G_isNull(self.fixedRNode) == false then
        self.fixedRNode:removeFromParentAndCleanup(true)
        self.fixedRNode = nil
    end
    self.fixedRNode = CCNode:create()
    self.fixedRNode:setAnchorPoint(ccp(0.5, 0.5))
    self.fixedRNode:setPosition(self.iconLX, self.tvY+self.tvH/2)
    self.rBg:addChild(self.fixedRNode, 1)

    local giftCfg = acJyxzVoApi:getGiftCfg(self.selectGiftIdx)
    local fixedReward = FormatItem(giftCfg.r, nil, true)
    local nodeH = #fixedReward*(self.iconH + self.iconInterval)-self.iconInterval
    
    for k, v in pairs(fixedReward) do
        local icon,iconScale = G_getItemIcon(v,self.iconH,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(0, nodeH-(k-1)*(self.iconH+self.iconInterval)-self.iconH/2)
        self.fixedRNode:addChild(icon, 1)

        if v.type=="p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
        end

        local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(ccp(icon:getPositionX()+self.iconH/2-5, icon:getPositionY()-self.iconH/2+5))
        self.fixedRNode:addChild(numLabel, 2)
    end
    self.fixedRNode:setContentSize(CCSizeMake(1, nodeH))
end

function acJyxzTab1:addSwitchBox()

    local giftCfgTb = acJyxzVoApi:getGiftCfg()

    local maxPageNum = #giftCfgTb

    local slideAreaW=G_SW
    local slideArea = CCRect(0, G_SH-630, slideAreaW, 235)
    local item_scaleTb = {0.5, 0.75, 1, 0.75, 0.5}
    local itemY = 95
    local item_posTb = {ccp(slideAreaW*0.5-512, itemY-5), ccp(slideAreaW*0.5 - 212, itemY-5), ccp(slideAreaW*0.5, itemY), ccp(slideAreaW*0.5+212, itemY-5), ccp(slideAreaW*0.5 + 512, itemY-5)}
    
    local arrowPosY = slideArea:getMinY() + 45
    local targetTintTb = {180, 180, 255, 180, 180}

    local function creatBoxItemCallBack(pageId, ischeck)
        local imgStr = "ac_jyxz_gift"..pageId..".png"
        local boxSp = CCSprite:createWithSpriteFrameName(imgStr)
        return boxSp
    end

    local function turnPageCallback(pageId)
        if self.boxPage and self.boxPage.refreshItem then
            self.boxPage:refreshItem(pageId, false)
        end
    end

    local function showPageDetail(pageId)
        self.selectGiftIdx = pageId

        self:addBottomInfo()
        self:refreshRewardContent()
        self:refreshRedPoint()
    end

    require "luascript/script/global/ScrollPage"
    local controller = {pos = item_posTb, scale = item_scaleTb, tint = targetTintTb, mt = 0.3, slideArea = slideArea, createScrollItemCallback = creatBoxItemCallBack, turnPageCallback = turnPageCallback, callback = showPageDetail, scrollArrow = {pic = "ac_jyxz_arrow.png", lpos = ccp(40, arrowPosY), rpos = ccp(G_SW - 40, arrowPosY), lTag=1000, rTag=2000}, priority = (-(self.layerNum - 1) * 20 - 3)}

    local pageIdArr = {}
    for k = 1, 3 do
        local page = self.selectGiftIdx + (k - 2)
        if page > maxPageNum then
            page = page - maxPageNum
        elseif page <= 0 then
            page = page + maxPageNum
        end
        table.insert(pageIdArr, page)
    end

    local boxPage = ScrollPage:create(pageIdArr, maxPageNum, controller, self.layerNum)
    boxPage.bgLayer:setPosition(0, 0)
    self.bgLayer:addChild(boxPage.bgLayer, 1)
    self.boxPage = boxPage

    local lArrow = self.boxPage.bgLayer:getChildByTag(1000)
    local rArrow = self.boxPage.bgLayer:getChildByTag(2000)

    -- 左右的奖励红点
    local rpY = arrowPosY + 20
    self.lRed = G_addSp(lArrow, ccp(20, G_getH(lArrow)-15), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5),childNum=2,noTouch=true})
    self.rRed = G_addSp(rArrow, ccp(G_getW(rArrow)-20, G_getH(rArrow)-15), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5),childNum=2,noTouch=true})
    self:refreshRedPoint()
end

function acJyxzTab1:refreshRedPoint()
    -- self.lRed:setVisible(false)
    -- self.rRed:setVisible(false)
    -- do return end
    local giftTb = acJyxzVoApi:getGiftCfg()
    local gNum = #giftTb
    local curPage = self.selectGiftIdx
    local nextPage = curPage + 1
    local prePage = curPage - 1
    if self.lRed and G_isNull(self.lRed) == false then
        if prePage < 1 then
            self.lRed:setVisible(false)
        else
            self.lRed:setVisible(acJyxzVoApi:getGiftRewardFlag(prePage) == 0)
        end
    end
    if self.rRed and G_isNull(self.rRed) == false then
        if nextPage > gNum then
            self.rRed:setVisible(false)
        else
            self.rRed:setVisible(acJyxzVoApi:getGiftRewardFlag(nextPage) == 0)
        end
    end
end

-- 切换宝箱和固定奖励展示
function acJyxzTab1:addBottomInfo()
    if self.bottomLayer and G_isNull(self.bottomLayer, "CCLayer")==false then
        self.bottomLayer:removeFromParentAndCleanup(true)
        self.bottomLayer = nil
    end
    self.bottomLayer = CCLayer:create()
    self.bottomLayer:setPosition(ccp(0, 0))
    self.bottomLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.bottomLayer, 1)

    local giftCfgTb = acJyxzVoApi:getGiftCfg()
    -- -- 宝箱展示部分
    -- local boxPicStr = "ac_jyxz_gift"..self.selectGiftIdx..".png"
    -- local giftSp = G_addSp(self.bottomLayer, ccp(G_SW/2, self.topBoxY), boxPicStr, {anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- -- 左右切换按钮
    -- local function changePage(a, b, tag)
    --     if G_checkClickEnable()==false then
    --         do return end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)

    --     if tag == 1 then -- 左
    --         self.selectGiftIdx = self.selectGiftIdx - 1
    --     elseif tag == 2 then -- 右
    --         self.selectGiftIdx = self.selectGiftIdx + 1
    --     end
    --     self:addBottomInfo()
    --     self:refreshRewardContent()
    -- end

    -- if self.selectGiftIdx > 1 then -- 左
    --     local arrowL = G_addSp(self.bottomLayer, ccp(40, self.topBoxY-50), "ac_jyxz_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=changePage, tag=1})
    --     arrowL:setFlipX(true)
    -- end

    -- if self.selectGiftIdx < #giftCfgTb then -- 右
    --     G_addSp(self.bottomLayer, ccp(G_SW-40, self.topBoxY-50), "ac_jyxz_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=changePage, tag=2})
    -- end

    -- 购买按钮
    local btnY = G_is5x(93, 40)
    local selectGiftCfg = giftCfgTb[self.selectGiftIdx]
    local buyType = selectGiftCfg.weight -- （1免费  2钻石  3直购）
    local rFlag, curBuyNum = acJyxzVoApi:getGiftRewardFlag(self.selectGiftIdx) -- 是否有可领取的奖励（0 可领奖 -1 没买 -2 已买完），当前已经购买的次数
    local btnStr = ""
    local btnPic = "newUI_btn8.png"
    if rFlag == 0 then
        btnPic = "newUI_btn10.png"
        btnStr = getlocal("daily_scene_get")
        if buyType == 1 then
            btnStr = getlocal("daily_lotto_tip_2")
        end
    elseif rFlag == -2 then
        btnStr = getlocal("soldOut")
        if buyType == 1 then
            btnStr = getlocal("activity_hadReward")
        end
    elseif rFlag == -1 then
        if buyType == 3 then -- 直购类型
            local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
            local moneyNum = RMBTb[selectGiftCfg.rechargeCN].rmb
            local payCfg=G_getPayCfg("platCfgStoreCfg")
            local mType=payCfg.moneyType[GetMoneyName()]
            if G_isZhCN() == false then
                moneyNum=G_getMoney_new(selectGiftCfg.rechargeGER)
            end
            btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
        end
    end

    local function buyFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acJyxzVoApi:isRewardTime(true) == true then
            do return end
        end

        local function reqCallBack()
            self:updateUI()
        end

        if buyType == 3 then
            if rFlag == 0 then -- 领奖
                acJyxzVoApi:getZGReward(self.selectGiftIdx, reqCallBack)
            else -- 购买
                local priceCN = selectGiftCfg.rechargeCN
                local priceDE = selectGiftCfg.rechargeGER
                local parStr=(zgmatchCfg.jyxz+priceCN-1).."_"..self.selectGiftIdx
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
                        socketHelper:jzpy_testPay(parStr,callBack)
                    ----- 直购测试接口 --------
                else
                    if G_isGermony() == true then
                        parStr=(zgmatchCfg.jyxz+priceDE-1).."_"..self.selectGiftIdx
                        G_goZeroPay(priceDE,parStr,self.layerNum+1)
                    else
                        vipVoApi:gotoRecharge_forZeroPay(priceCN, parStr)
                    end
                    G_closeAllCommonDialog()
                end
            end
        else
            local costGem = selectGiftCfg.dim or 0 -- 需要钻石的数量
            local function realBuy()
                acJyxzVoApi:buy_gemGift(self.selectGiftIdx, reqCallBack, costGem)
            end
            if costGem > 0 then
                G_checkGem(costGem,getlocal("ac_jhxg_lb4",{costGem}),self.layerNum+1,realBuy)
            else
                realBuy()
            end
        end
    end

    local btnBuy = G_addBtn(self.bottomLayer,self.layerNum,ccp(G_SW/2, btnY),btnStr,btnPic,btnPic,buyFunc,{anchorCcp=ccp(0.5,0.5)})
    if rFlag == -2 then
        btnBuy:setEnabled(false)
    end
    if selectGiftCfg.lim then -- 限购次数
        local buyLimit = selectGiftCfg.lim
        local lbStr = getlocal("ac_jyxz_acLimit", {math.max(buyLimit-curBuyNum, 0), buyLimit})
        if selectGiftCfg.reset == 1 then
            lbStr = getlocal("ac_jyxz_dailyLimit", {math.max(buyLimit-curBuyNum, 0), buyLimit})
        end
        G_addLb(btnBuy, ccp(G_getW(btnBuy)/2, G_getH(btnBuy)+20), lbStr, G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    end
    if rFlag == -1 then
        if buyType == 2 then -- 钻石购买
            local needGemCount = selectGiftCfg.dim -- 需要钻石的数量
            local ownGemCount = playerVoApi:getGems()
            local gemNeedNode = CCNode:create()
            gemNeedNode:setAnchorPoint(ccp(0.5, 0.5))
            btnBuy:addChild(gemNeedNode, 2)
            gemNeedNode:setPosition(getCenterPoint(btnBuy))
    
            local nodeW = 0
            local iconSize = 40
            local gemIcon = G_addSp(gemNeedNode, ccp(0, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
            gemIcon:setScale(iconSize/G_getH(gemIcon))
        
            nodeW = nodeW + iconSize
            local numLb = G_addLb(gemNeedNode, ccp(nodeW, 0), needGemCount, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
            nodeW = nodeW + G_getW(numLb)
            gemNeedNode:setContentSize(CCSizeMake(nodeW,1))
            -- 字体颜色
            if ownGemCount >= needGemCount then
                numLb:setColor(G_ColorWhite)
            else
                numLb:setColor(G_ColorRed)
            end
        elseif buyType == 3 then -- 直购
            -- VIP点数
            local vipPic = G_addSp(btnBuy, ccp(btnBuy:getContentSize().width + 10, G_getH(btnBuy)/2), "vipPoint.png",{scale=0.5, anchorCcp=ccp(0, 0.5)})
            if G_isZhCN() == false then
                G_addLb(vipPic, ccp(G_getW(vipPic) + 10, G_getH(vipPic)/2), selectGiftCfg.vipPointGem, 40)
            else
                G_addLb(vipPic, ccp(G_getW(vipPic) + 10, G_getH(vipPic)/2), selectGiftCfg.vipPointCN, 40)
            end
        end
    end
end

function acJyxzTab1:refreshRewardContent()
    self:addFixedReward()

    local giftCfg = acJyxzVoApi:getGiftCfg(self.selectGiftIdx)
    local randomRTb = {}
    if giftCfg.pool then
        local randomRCfg = acJyxzVoApi:getAcCfg(giftCfg.pool)
        randomRTb = FormatItem(randomRCfg, nil, true)
        self.noRewardLb:setVisible(false)
        self.cellH=math.ceil(#randomRTb/self.eachLineNum)*(self.iconH+self.iconInterval)
    end

    if self.rTv then
        self.rTv:reloadData()
    end
end

function acJyxzTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        self:addBottomInfo()
    end
end

function acJyxzTab1:tick()
    local vo=acJyxzVoApi:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
        if acJyxzVoApi:isToday() == false then -- 重置每日限购箱子的购买次数
            local giftTb = acJyxzVoApi:getGiftCfg()
            for k, v in pairs(giftTb) do
                if v.reset == 1 and vo.buy then
                    vo.buy[k] = {0, 0}
                end
            end
        end
    end
end