-- 吉运扭蛋 活动主界面
acJyndDialog=commonDialog:new()

function acJyndDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBsky/acBsky")
    G_ap("public/acJynd/acJyndImages")

    return nc
end

function acJyndDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local function refreshFunc()
        self:addMainContent()
    end
    acJyndVoApi:requestInitData(refreshFunc)
end

function acJyndDialog:addMainContent()
    -- 活动时间
    local timeStr = acJyndVoApi:getTimeStr()
    local timeLb = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-100), timeStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, timeLb:getPositionY()), 6, "ac_jynd_info",{touchNum=5, childNum=3, anchorCcp=ccp(1,0.5), paramTb={{acJyndVoApi:getAcCfg("vipnum")}, {}, {}, {}, {}, {acJyndVoApi:getAcCfg("rewardnum")}}})

    self.maxPoint = acJyndVoApi:getAcCfg("vipnum")
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acJynd/ac_jynd_bkg1.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    local bgH = G_getH(bkg)
    local bgW = G_getW(bkg)
    -- 标题
    local titleLb = G_addWrapLb(bkg, ccp(bgW/2, bgH-145), getlocal("ac_jynd_lbTitle"), G_getLS(36, 28), bgW-20, {anchorCcp=ccp(0.5, 0.5),lbType="center"})
    -- 描述
    local descBg = G_addSp(bkg, ccp(bgW/2, bgH-190), "ac_jynd_txtBg.png", {anchorCcp=ccp(0.5,0), childNum=1})
    local descLb = G_addWrapLb(descBg, getCenterPoint(descBg), getlocal("ac_jynd_lbTitleDesc"), G_getLS(20, 18), G_getW(descBg)-20, {anchorCcp=ccp(0.5, 0.5),lbType="center", fColor=ccc3(101, 74, 58)})
    
    -- vip点数进度条
    self.barW = 555
    local proY = G_is5x(bgH-960, 180)
    local curPoint = acJyndVoApi:getCurVP()
    AddProgramTimer(self.bgLayer,ccp(G_SW/2, proY),11,12,nil,"ac_jynd_proBg.png", "ac_jynd_pro.png",13,2,1,nil,nil,5)
    local proBar = tolua.cast(self.bgLayer:getChildByTag(11),"CCProgressTimer")
    local per = math.min(curPoint/self.maxPoint,1)
    proBar:setPercentage(per*100)
    self.pro = proBar

    self.proBarLb = G_addLb(self.bgLayer, ccp(G_SW/2, proY), getlocal("ac_redbagback_lb3", {math.min(self.maxPoint, curPoint), self.maxPoint}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=6})
    -- 进度描述
    local descY = G_is5x(proY-25, proY-15)
    local lbColor = G_is5x(G_ColorWhite, ccc3(0, 0, 0))
    G_addWrapLb(self.bgLayer, ccp(G_SW/2, descY), getlocal("ac_jynd_lbProDesc",{self.maxPoint}), G_getLS(20, 18), G_SW-20, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", fColor=lbColor})

    self:addShowReward()
    self:addItemInfo()

    self.exitSp = G_addSp(bkg, ccp(175, bgH-820), "ac_jynd_exit.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
end

-- 各个位置的奖励展示以及vip点数进度刷新
function acJyndDialog:addShowReward()
    if self.rewardBg and tolua.cast(self.rewardBg, "LuaCCScale9Sprite") then
        self.rewardBg:removeFromParentAndCleanup(true)
        self.rewardBg = nil
    end
    local bgY = G_SH-80
    local rewardBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, bgY), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(G_SW, bgY), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})
    self.rewardBg = rewardBg

    local curDay = acJyndVoApi:getAcCurDay()
    local todayDrawFlag = acJyndVoApi:getDrawFlag(curDay) -- 今天抽过奖没

    local btnY = G_is5x(G_getH(rewardBg) - 845, G_getH(rewardBg) - 830)
    local btnX = 412
    -- 抽奖按钮
    local function drawFunc()
        if todayDrawFlag ~= 0 then
            do return end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 没选奖励的话不能抽奖
        local rTb, emptyPosNum = acJyndVoApi:getPosRewardInfo()
        if emptyPosNum > 0 then
            G_showTipsDialog(getlocal("ac_concharge_lab4"))
            do return end
        end

        local function reqCallBack(retData)
            local function showBubbleEff()
                -- 抽奖特效
                if self.itemBg and tolua.cast(self.itemBg, "LuaCCScale9Sprite") then
                    self.itemBg:removeFromParentAndCleanup(true)
                    self.itemBg = nil
                end
                local function effEnd()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        -- 奖励展示
                        -- local retData = {reward={dmt={{p22=100,index=1}}}}
                        if retData.reward then
                            self:showResult(retData)
                        else
                            self:updateUI()
                        end
                    end
                end
                G_addOneEff(self.bgLayer, ccp(G_SW/2, G_SH), 18, "ac_jynd_bubbleEff", {startIdx=3,delay=0.1, childNum=4, anchorCcp=ccp(0.5, 1), isblend=false, scale=1.0, isOne=true, callBack=effEnd})
            end
            -- 按钮转动
            local callFunc=CCCallFunc:create(showBubbleEff)
            self.exitSp:runAction(G_getActionSequence({CCRotateBy:create(0.3, 35) ,callFunc}))
        end
        acJyndVoApi:draw(reqCallBack)
    end
    local btnStr = getlocal("ac_jynd_btnDraw")
    if todayDrawFlag == -2 then
        btnStr = getlocal("activity_vipAction_hadDay")
    end   

    local btnSp1 = G_addSp(rewardBg, ccp(btnX, btnY), "ac_jynd_btnDraw.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=drawFunc})
    local btnSp2 = G_addSp(rewardBg, ccp(btnX, btnY), "ac_jynd_btnDrawDown.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=drawFunc})
    local btnLb = G_addWrapLb(btnSp2, getCenterPoint(btnSp2), btnStr, G_getLS(20, 18), G_getW(btnSp2)-20, {anchorCcp=ccp(0.5, 0.5),lbType="center",fColor=ccc3(0, 0, 0)})
    if todayDrawFlag ~= 0 then -- 抽过了||进度不够
        btnSp2:setOpacity(255)
        btnSp1:setOpacity(0)
    else
        btnSp2:setOpacity(0)
        btnSp1:setOpacity(255)
    end
    -- 道具图标
    local nodeW = 0
    local nodeX
    local nodeY = btnY + 70
    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5,0.5))
    rewardBg:addChild(itemNode, 3)

    -- 道具图标
    local iconSize = 50
    local itemIcon = G_addSp(itemNode, ccp(nodeW, 0), "commonPropIcon_jynd_p1.png", {anchorCcp=ccp(0,0.5), childNum=2})
    itemIcon:setScale(iconSize/G_getW(itemIcon))
    nodeW = nodeW + iconSize + 20

    -- 可抽奖次数
    local vo = acJyndVoApi:getAcVo()
    local canDrawNum = 0
    if vo and vo.ln then
        canDrawNum = vo.ln
    end
    local numLb = G_addLb(itemNode, ccp(nodeW, 0), getlocal("fireLand_bloodNum", {canDrawNum}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2})
    nodeW = nodeW + G_getW(numLb) + 20

    -- 加号
    local function touchAdd()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if todayDrawFlag == -1 then -- 进度不够，跳转到充值界面
            -- 测试代码
            if G_curPlatName() == "0" then
                local function callBack()
                    G_closeAllCommonDialog()
                end
                socketHelper:jynd_addVP(100, callBack)
            else
                vipVoApi:showRechargeDialog(self.layerNum)
                self:close()
            end
        else
            vipVoApi:showRechargeDialog(self.layerNum)
            self:close()
        end
    end
    local btnAddPoint = G_addBtn(itemNode, self.layerNum, ccp(nodeW, 3), "", "newUI_plusBtn.png", "newUI_plusBtn.png", touchAdd, {anchorCcp=ccp(0,0.5), childNum=2})
    nodeW = nodeW + G_getW(btnAddPoint)
    itemNode:setContentSize(CCSizeMake(nodeW,1))
    itemNode:setPosition(ccp(btnX, nodeY))

    -- 一张底图
    local itemBg = G_addScale9Sp(itemNode, ccp(10, 0), "BlackBg.png", CCRect(5, 5, 1, 1), CCSizeMake(nodeW-20, 20), {anchorCcp=ccp(0, 0.5), opacity=180, childNum=1})
end

-- 奖励展示
function acJyndDialog:showResult(retData)
    local rInfo = {}
    local tempR = FormatItem(retData.reward)
    for k, v in pairs(tempR) do
        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
        table.insert(rInfo, v)
    end

    local function effEnd()
        G_showRewardTip(rInfo,true)

        if self.effBg and tolua.cast(self.effBg, "LuaCCSprite") then
            self.effBg:removeFromParentAndCleanup(true)
            self.effBg = nil
        end
        self:updateUI()
    end
    local blackBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=5, touchNum=10, callFun=effEnd, layerNum=self.layerNum})
    self.effBg = blackBg
    local rBg = G_addSp(blackBg, ccp(G_getW(blackBg)/2, G_getH(blackBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, layerNum=self.layerNum, touchNum=11})
    local bw=G_getW(rBg)
    local bh=G_getH(rBg)

    local sx=G_SW*0.5
    local sy=bh-20
    G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(36,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10})

    local rNum = SizeOfTable(rInfo)
    local iconW=100
    local iconY=bh-150
    local iconInterval=10
    local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)

    for k, v in pairs(rInfo) do
        local showIcon, iconScale = G_getItemIcon(v, iconW, false)
        showIcon:setAnchorPoint(ccp(0.5, 0.5))
        showIcon:setPosition(ccp(sxIcon+(k-1)*(iconW+iconInterval), iconY))
        rBg:addChild(showIcon, 1)

        if superRInfo and superRInfo.type == v.type and superRInfo.key == v.key then
            G_addOneEff(rBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end

        local numLb=G_addLb(rBg, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..v.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
    end

    G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
end


-- 奖励图标展示
function acJyndDialog:addItemInfo()
    if self.itemBg and tolua.cast(self.itemBg, "LuaCCScale9Sprite") then
        self.itemBg:removeFromParentAndCleanup(true)
        self.itemBg = nil
    end
    local bgY = G_SH
    local itemBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, bgY), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, opacity=0})
    self.itemBg = itemBg

    local itemPosCfg = {
        {pos=ccp(314.5, 716.5), isEmpty=false, rot=15},
        {pos=ccp(422.5, 680.5), isEmpty=false, rot=10},
        {pos=ccp(513.5, 593.5), isEmpty=false, rot=0},
        {pos=ccp(485.5, 465.5), isEmpty=false, rot=-10},
        {pos=ccp(393.5, 444.5), isEmpty=false, rot=-30},
        {pos=ccp(312.5, 515.5), isEmpty=false, rot=5},
        {pos=ccp(310.5, 609.5), isEmpty=false, rot=45},
        {pos=ccp(217.5, 663.5), isEmpty=false, rot=35},
        {pos=ccp(130.5, 588.5), isEmpty=false, rot=15},        
        {pos=ccp(401.5, 568.5), isEmpty=false, rot=10},

        {pos=ccp(249.5, 559.5), isEmpty=true, showPic="ac_jynd_bubble5.png"},
        {pos=ccp(199.5, 473), isEmpty=true, showPic="ac_jynd_eBubble5.png"},
        {pos=ccp(145.5, 483), isEmpty=true, showPic="ac_jynd_eBubble6.png"},
        {pos=ccp(243.5, 412), isEmpty=true, showPic="ac_jynd_eBubble5.png"},
        {pos=ccp(91.5, 449), isEmpty=true, showPic="ac_jynd_eBubble4.png"},
        {pos=ccp(73.5, 403), isEmpty=true, showPic="ac_jynd_eBubble3.png"},
        {pos=ccp(99.5, 393), isEmpty=true, showPic="ac_jynd_eBubble3.png"},
        -- {pos=ccp(158.5, 388), isEmpty=true, showPic="ac_jynd_bubble5.png"},
        {pos=ccp(318.5, 416), isEmpty=true, showPic="ac_jynd_eBubble2.png"},
        -- {pos=ccp(317.5, 382), isEmpty=true, showPic="ac_jynd_bubble5.png"},
        -- {pos=ccp(400.5, 361), isEmpty=true, showPic="ac_jynd_bubble5.png"},
        {pos=ccp(469.5, 390), isEmpty=true, showPic="ac_jynd_eBubble4.png"},
        -- {pos=ccp(520.5, 359), isEmpty=true, showPic="ac_jynd_bubble5.png"},
        {pos=ccp(556.5, 418), isEmpty=true, showPic="ac_jynd_eBubble2.png"},
        -- {pos=ccp(585.5, 375), isEmpty=true, showPic="ac_jynd_bubble5.png"},
        {pos=ccp(245.5, 453), isEmpty=true, showPic="ac_jynd_eBubble4.png"},
        {pos=ccp(150.5, 420), isEmpty=true, showPic="ac_jynd_eBubble2.png"},        
    }
    local bubbleNum = SizeOfTable(itemPosCfg)
    local rNum = acJyndVoApi:getAcCfg("rewardnum")
    local posRewardInfo = acJyndVoApi:getPosRewardInfo()
    local itemW = 80
    local curDrawTime = acJyndVoApi:getDrawTime() -- 当前已经抽奖的次数
    -- 选择奖励
    local function chooseR(a, b, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function confirmCallBack(posParam)
            local function callback()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:updateUI()
                end
            end
            acJyndVoApi:selectReward(posParam, callback)
        end

        acJyndVoApi:showSelectRSD(self.layerNum+1, confirmCallBack)
    end
    for i = 1, bubbleNum, 1 do
        local posX, posY = itemPosCfg[i].pos.x, G_getH(itemBg) - (1136 - itemPosCfg[i].pos.y)
        local bubbleSp
        if itemPosCfg[i].isEmpty == true then
            bubbleSp = G_addSp(self.itemBg, ccp(posX, posY), itemPosCfg[i].showPic, {anchorCcp=ccp(0.5,0.5), childNum=1})
        else
            local posKey = "pos_"..i
            local rData = posRewardInfo[posKey]
            local pcfg = rData.cfg -- 配置
            local showReward = rData.showR -- 展示的奖励
            local needChoose = rData.needChoose -- 是不是需要选奖励
            local hasDrawn = rData.hasDrawn -- 被抽到了吗
    
            local colorIndex = 1
            if pcfg and pcfg.showColor then
                colorIndex = pcfg.showColor
            end
            local bubbleStr = "ac_jynd_bubble"..colorIndex..".png"
            
            if hasDrawn == true then -- 已经抽到了
                bubbleSp = G_addSp(self.itemBg, ccp(posX, posY) , bubbleStr, {anchorCcp=ccp(0.5,0.5), childNum=2})
            else
                bubbleSp = G_addSp(self.itemBg, ccp(posX, posY) , bubbleStr, {anchorCcp=ccp(0.5,0.5), childNum=3})
                if showReward == nil then -- 需要选奖励的
                    local addSp = G_addSp(bubbleSp, getCenterPoint(bubbleSp), "ac_jynd_btnAdd.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=5, callFun=chooseR, tag=i})
                else
                    local icon, iconScale = G_getItemIcon(showReward, itemW, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
                    icon:setAnchorPoint(ccp(0.5, 0.5))
                    icon:setPosition(getCenterPoint(bubbleSp))
                    bubbleSp:addChild(icon, 2)
                    if showReward.type == "p" then
                        G_showPropDetail2(showReward.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 6)
                    end
        
                    local numLabel = GetTTFLabel("x"..FormatNumber(showReward.num), 20)
                    numLabel:setAnchorPoint(ccp(1, 0))
                    numLabel:setPosition(ccp(icon:getPositionX()+itemW/2-5, icon:getPositionY()-itemW/2+5))
                    bubbleSp:addChild(numLabel, 3)
        
                    if needChoose == true and curDrawTime <= 0 then -- 没抽过奖才可以更换奖励
                        G_addSp(bubbleSp, ccp(G_getW(bubbleSp), 0), "ac_jynd_btnChange.png", {anchorCcp=ccp(1,0), childNum=4, layerNum=self.layerNum, touchNum=7, callFun=chooseR, tag=i})
                    end
                    -- icon:setRotation(math.random(-15, 15))
                end
                if colorIndex >=5 then
                    local glowSp = G_addSp(bubbleSp, getCenterPoint(bubbleSp), "ac_jynd_glow.png", {anchorCcp=ccp(0.5, 0.5), childNum=5, opacity=0})
                    glowSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(0.75), CCFadeOut:create(0.75)})))
                end
            end
        end
        if bubbleSp then
            if itemPosCfg[i].rot then
                bubbleSp:setRotation(itemPosCfg[i].rot)
            else
                bubbleSp:setRotation(math.random(-45, 45))
            end
        end
    end
end

-- 刷新进度值
function acJyndDialog:refreshPro()
    local curPoint = acJyndVoApi:getCurVP()
    if self.pro and tolua.cast(self.pro, "CCProgressTimer") then
        local per = math.min(curPoint/self.maxPoint,1)
        self.pro:setPercentage(per*100)
    end
    if self.proBarLb and tolua.cast(self.proBarLb, "CCLabelTTF") then
        self.proBarLb:setString(getlocal("ac_redbagback_lb3", {math.min(self.maxPoint, curPoint), self.maxPoint}))
    end
end

function acJyndDialog:updateUI(stayPos, oilFlyBeginPos, needMove)
    local acVo = acJyndVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        self:addShowReward()
        -- 刷新进度值
        self:refreshPro()
        -- 刷新道具展示
        self:addItemInfo()
    end
end

function acJyndDialog:tick()
    local vo = acJyndVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
end

function acJyndDialog:dispose()
    G_rj("public/acJynd/ac_jynd_bkg1.jpg")
    G_rp("public/acBsky/acBsky")
    G_rp("public/acJynd/acJyndImages")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

