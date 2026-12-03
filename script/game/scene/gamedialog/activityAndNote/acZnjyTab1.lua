-- 周年集运页签1 红包兑换页签
acZnjyTab1=commonDialog:new()

function acZnjyTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.refreshNoticeInterval = 120

    return nc
end

function acZnjyTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.noticeList = {}

    self:initTableView()
    return self.bgLayer
end

function acZnjyTab1:initTableView()
    local vo=acZnjyVoApi:getAcVo()
    
    local reward = FormatItem(vo.acCfg.pool, nil, true)
    
    if self.parent and self.parent.contentPosY then
        self.tvH = self.parent.contentPosY - 35
    end

    -- 背景图
    local bkgContentStr = "public/acZnjy/ac_znjy_content_Bkg.jpg"
    local tvY = 5
    if vo.appear == 2 then
        bkgContentStr = "public/acZnjy/ac_znjy_content_v2_Bkg.jpg"
        self.tvH = self.parent.contentPosY
        tvY = 0
    elseif vo.appear == 3 or  vo.appear == 4 then
        bkgContentStr = "public/acZnjy/ac_znjy_content_Bkg_v3.jpg"
        self.tvH = self.parent.contentPosY + 300
        tvY = 0
    elseif vo.appear == 5 then
        bkgContentStr = "public/acZnjy/ac_znjy_content_Bkg_v5.jpg"
        self.tvH = self.parent.contentPosY + 300
        tvY = 0
    elseif vo.appear == 6 then
        bkgContentStr = "public/acZnjy/ac_znjy_content_Bkg_v6.jpg"
        self.tvH = self.parent.contentPosY + 300
        tvY = 0
    end
    local contentBkg = G_addSp_noPlist(self.bgLayer, bkgContentStr, ccp(G_SW * 0.5, self.parent.contentPosY + 180), {anchorCcp=ccp(0.5,1), childNum = 1})
    self.contentBkg = contentBkg
    local contentBkgWidth = G_getW(self.contentBkg)
    local contentBkgHeight = G_getH(self.contentBkg)

    -- tab按钮下的一行描述
    local tip = G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)*0.5, self.parent.contentPosY), getlocal("ac_znjy_lb3"), G_getLS(20,16), G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    if vo.appear == 3 or vo.appear == 4 then
        tip:setPositionY(tip:getPositionY() + 150)
        tip:setColor(ccc3(243, 209, 92))
    end
    if vo.appear == 5 or vo.appear == 6 then
        tip:setPositionY(tip:getPositionY() + 150)
        tip:setColor(ccc3(243, 209, 92))
    end
    -- log按钮
    local function showLog()
        self:showLogDialog()
    end
    if vo.appear ~= 3 and vo.appear ~= 4 and vo.appear ~= 5 and vo.appear ~= 6 then
        local historyBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 10, self.parent.contentPosY + 10), "", "ac_common_log2.png", "ac_common_log2.png", showLog, {anchorCcp=ccp(1, 1), childNum = 6, touchNum=6})
    end
    -- tableview
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,tvY), nil, CCSizeMake(G_SW, self.tvH), callFun, callFun2, self.tvH, 1, {childNum = 3})

    -- 滚动消息底下的黑条
    local noticeBgSize = CCSizeMake(G_getW(self.bgLayer) - 150, 40)
    self.noticeBgSize = noticeBgSize
    local noticeBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    noticeBg:setContentSize(noticeBgSize)
    noticeBg:setAnchorPoint(ccp(0.5, 1))
    noticeBg:setPosition(ccp(G_getW(self.bgLayer)/2, self.parent.contentPosY))
    self.bgLayer:addChild(noticeBg, 3)
    self.noticeBg = noticeBg
    noticeBg:setVisible(#self.noticeList > 0)

    local noticeLb = GetTTFLabel(" ", G_getLS(20,16))
    noticeLb:setAnchorPoint(ccp(0.5, 1))
    noticeLb:setPosition(ccp(noticeBgSize.width/2, -5))
    noticeLb:setTag(102)

    -- 遮罩
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(noticeBgSize.width, noticeBgSize.height))
    clipper:setAnchorPoint(ccp(0.5, 1))
    clipper:setPosition(ccp(G_getW(self.bgLayer)/2, self.parent.contentPosY))
    local stencil=CCDrawNode:getAPolygon(noticeBgSize, 1, 1)
    clipper:setStencil(stencil) --遮罩
    clipper:addChild(noticeLb)
    clipper:setTag(101)
    self.bgLayer:addChild(clipper, 4)

    self.noticeIntervals = 1.5
    self.noticeBeginIndex = 0 -- 从第几条开始播

    local function createNoticeFun()
        self.noticeBeginIndex = self.noticeBeginIndex + 1
        if self.noticeList[self.noticeBeginIndex] == nil then
            self.noticeBeginIndex = 1
        end
        if #self.noticeList > 0 then
            self.noticeBg:setVisible(true)
        end
        self:showNoticeEffect()
    end 
    self.noticeTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(createNoticeFun,self.noticeIntervals,false)    
end

function acZnjyTab1:tvHandler(cell,idx,cellH)
    local vo=acZnjyVoApi:getAcVo()

    -- 红包图标
    local redBagStr = "acZnjy_icon_redBag.png"
    if vo.appear == 5 or vo.appear == 6 then
        redBagStr = "acZnjy_icon_redBag_v5.png"
    end
    local redBagSp = G_addSp(cell, ccp(G_SW - 100, 60), redBagStr, {anchorCcp=ccp(1, 0.5), childNum=3})

    if vo.appear == 5 or vo.appear == 6 then
        redBagSp:setPosition(G_SW-70,G_isIPad(60,160))
    end

    local redBagNum = vo.p.p -- 红包数量
    local redBagLb = G_addLb(cell, ccp(redBagSp:getPositionX() + 10, redBagSp:getPositionY()), "x"..redBagNum, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), childNum=3})

    -- log按钮
    local function showLog()
        self:showLogDialog()
    end
    if vo.appear == 3 or vo.appear == 4 then
        local historyBtn = G_addBtn(cell, self.layerNum, ccp(100, 60), "", "ac_znjy_history.png", "ac_znjy_history.png", showLog, {anchorCcp=ccp(1, 0.5), childNum = 6, touchNum=6})
    end
    if vo.appear == 5 or vo.appear == 6 then
        local historyBtn = G_addBtn(cell, self.layerNum, ccp(70, G_isIPad(60,160)), "", "ac_znjy_history.png", "ac_znjy_history.png", showLog, {anchorCcp=ccp(1, 0.5), childNum = 6, touchNum=6})
    end
    -- 兑换按钮 （换红包或者抽奖）
    local canDraw = acZnjyVoApi:checkCanDraw() -- 是否到了抽奖时间
    local function exchangeRedBag()
        -- 判断活动是否到了抽奖期
        if canDraw then -- 抽奖
            if redBagNum <= 0 then -- 红包不足
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_znjy_lb13"),30)
                do return end
            else
                local function refreshFun()
                    self:refreshLotteryLog()
                    self:updateUI()
                end
                acZnjyVoApi:lottery(refreshFun)
            end
        else -- 兑换红包
            local numTb = acZnjyVoApi:getWordNumTb5()
            if vo.appear == 6 then
                numTb = acZnjyVoApi:getWordNumTb6()
            end
            G_dayin(numTb)
            local minNum = numTb[1]
            for ii = 1, 5 do
                if numTb[ii] < minNum then
                    minNum = numTb[ii]
                end
            end
            if minNum > 0 then
                local function refreshFun()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_buySuccess"),30)
                    self:updateUI()
                end
                acZnjyVoApi:recharge(refreshFun, minNum)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_znjy_lb14"),30)
                do return end
            end
        end

    end
    local btnStr = getlocal("code_gift")
    if canDraw then
        btnStr = getlocal("plane2_lotteryBtn")
    end
    local btnSpStr1, btnSpStr2 = "acZnjy_exchangeBtn.png", "acZnjy_exchangeBtn_down.png"
    if vo.appear == 2 then
        btnSpStr1, btnSpStr2 = "acZnjy2_exchangeBtn.png", "acZnjy2_exchangeBtn_down.png"
    end
    if vo.appear == 5 or vo.appear == 6 then
        btnSpStr1, btnSpStr2 = "BtnRecharge_Down.png", "BtnRecharge_Down.png"
    end
    local exchangeBtn = G_addBtn(cell, self.layerNum, ccp(G_SW*0.5, redBagSp:getPositionY()), "", btnSpStr1, btnSpStr2, exchangeRedBag, {anchorCcp=ccp(0.5, 0.5), childNum=10, touchNum=6})
    local btnLb
    if vo.appear == 1 or vo.appear == 3 or vo.appear == 4 then
        btnLb = G_addLb(cell, ccp(G_SW*0.5, redBagSp:getPositionY() + 10), btnStr, G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(112,75,54), childNum = 11})
    elseif vo.appear == 2 then
        btnLb = G_addLb(exchangeBtn, getCenterPoint(exchangeBtn), btnStr, G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(112,75,54), childNum = 1})
        redBagSp:setPositionX(G_SW - 40)
        redBagLb:setPositionX(redBagSp:getPositionX() + 10)
    elseif vo.appear == 5 or vo.appear == 6 then
        btnLb = G_addLb(exchangeBtn, getCenterPoint(exchangeBtn), btnStr, G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum = 1})
    end
    -- 兑换按钮下面的一行描述
    G_addWrapLb(cell, ccp(G_SW*0.5, 20), getlocal("ac_znjy_lb2"), G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

    self:initCell(cell, cellH)
end

-- 内容主体
function acZnjyTab1:initCell(cell, cellH)
    local vo=acZnjyVoApi:getAcVo()

    -- 收集或赠送字图的弹板
    local function showGiveOrRequireDialog(object,fn,tag)
        local function refreshFun()
            self:updateUI()
        end
        acZnjyGiveOrReceiveDialog:showDialog(self.layerNum + 1, tag, refreshFun)
    end

    -- 字图
    local posTb = {ccp(100, cellH - 30), ccp(G_SW - 100, cellH - 30), ccp(G_SW/2, cellH - 40), ccp(180, cellH - 190), ccp(G_SW - 180, cellH - 190)}
    if vo.appear == 1 then
        for i = 1, 5 do    
            -- 字图的图片
            local anchorCcp = ccp(0.5, 1)
            local wordCardSp = G_addSp(cell, posTb[i], "acZnjy_icon_blue_p"..i..".png", {anchorCcp=anchorCcp, layerNum=self.layerNum, touchNum=5, callFun=showGiveOrRequireDialog, tag = i})
    
            local sx = 0
            local sy = 15
            if i == 2 or i == 5 then
                sx = 35
            elseif i == 1 or i == 4 then
                sx = 15
            elseif i == 3 then
                sx = 60
                sy = 50
            end
            -- 字图的数量
            local wordCardNum = acZnjyVoApi:getWordNumTb(i)
            local numLabel = GetTTFLabelWrap("x"..wordCardNum, G_getLS(20, 16),CCSizeMake(100,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(ccp(G_getW(wordCardSp) - sx, sy))
            wordCardSp:addChild(numLabel)
        end
    elseif vo.appear == 2 then
        -- 两行灯笼
        local scaleValue = G_is5x(1, 0.8)
        local lanternY = cellH
        local lantern1 = G_addSp(cell, ccp(108, lanternY), "ac_znjy2_lantern.png", {anchorCcp=ccp(0.5, 1), childNum=2, scale=scaleValue})
        local lantern2 = G_addSp(cell, ccp(540, lanternY), "ac_znjy2_lantern.png", {anchorCcp=ccp(0.5, 1), childNum=2, scale=scaleValue})
        local centerX = G_getW(lantern1)/2
        local posYTb = {365, 140, 365, 140}
        local centerPos = ccp(G_SW/2 + 20, lanternY - 10)
        for i = 1, 2 do -- 牛年
            -- 字图的数量
            local wordCardNum = acZnjyVoApi:getWordNumTb(i)

            -- 亮的灯笼背景
            local lanternBg = G_addSp(lantern1, ccp(centerX, posYTb[i]), "ac_znjy2_lantern_light.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
            lanternBg:setOpacity(0)

            local cardStr = "acZnjy_icon_2_dark_p"..i..".png"
            if wordCardNum > 0 then
                lanternBg:setOpacity(255)
                cardStr = "acZnjy_icon_2_light_p"..i..".png"
            end
            local wordCardSp = G_addSp(lanternBg, ccp(G_getW(lanternBg)/2, 98), cardStr, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=showGiveOrRequireDialog, tag = i})

            -- 数量展示
            G_addLb(lanternBg, ccp(G_getW(lanternBg) - 35, 60), "x"..wordCardNum, 20/scaleValue, {anchorCcp=ccp(1, 0), childNum=3, fColor=ccc3(84, 39, 23)})
        end

        for ii = 3, 4 do -- 大吉
            -- 字图的数量
            local wordCardNum = acZnjyVoApi:getWordNumTb(ii)

            -- 亮的灯笼背景
            local lanternBg = G_addSp(lantern2, ccp(centerX, posYTb[ii]), "ac_znjy2_lantern_light.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
            lanternBg:setOpacity(0)
            

            local cardStr = "acZnjy_icon_2_dark_p"..ii..".png"
            if wordCardNum > 0 then
                lanternBg:setOpacity(255)
                cardStr = "acZnjy_icon_2_light_p"..ii..".png"
            end
            local wordCardSp = G_addSp(lanternBg, ccp(G_getW(lanternBg)/2, 98), cardStr, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=showGiveOrRequireDialog, tag = ii})

            -- 数量展示
            G_addLb(lanternBg, ccp(G_getW(lanternBg) - 35, 60), "x"..wordCardNum, 20/scaleValue, {anchorCcp=ccp(1, 0), childNum=3, fColor=ccc3(84, 39, 23)})
        end

        -- 中间的一张字图
        local wordCardNum = acZnjyVoApi:getWordNumTb(5) -- 字图的数量

        -- 亮的灯笼背景
        local cardStr = "acZnjy_icon_2_light_p5.png"
        local wordCardSp = G_addSp(cell, centerPos, cardStr, {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=5, callFun=showGiveOrRequireDialog, tag = 5})
        wordCardSp:setScale(scaleValue)
        -- 数量展示
        G_addLb(wordCardSp, ccp(G_getW(wordCardSp) - 20, 140), "x"..wordCardNum, 20/scaleValue, {anchorCcp=ccp(1, 0), childNum=3, fColor=ccc3(84, 39, 23)})
    elseif vo.appear == 3 or vo.appear == 4 then
        local posTb = {ccp(100, cellH - 180), ccp(G_SW - 100, cellH - 180), ccp(G_SW/2, cellH - 190), ccp(160, cellH - 370), ccp(G_SW/2, cellH - 370), ccp(G_SW - 160, cellH - 370)}
        for i = 1, 6 do    
            -- 字图的图片
            local anchorCcp = ccp(0.5, 1)
            local wordCardSp = G_addSp(cell, posTb[i], "acZnjy_icon_blue_p"..i..".png", {anchorCcp=anchorCcp, layerNum=self.layerNum, touchNum=5, callFun=showGiveOrRequireDialog, tag = i})
    
            local sx = 0
            local sy = 15
            if i == 2 or i == 5 or i == 6 then
                sx = 35
            elseif i == 1 or i == 4 then
                sx = 15
            elseif i == 3 then
                sx = 60
                sy = 50
            end
            -- 字图的数量
            local wordCardNum = acZnjyVoApi:getWordNumTb4(i)
            local numLabel = GetTTFLabelWrap("x"..wordCardNum, G_getLS(20, 16),CCSizeMake(100,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(ccp(G_getW(wordCardSp) - sx, sy))
            wordCardSp:addChild(numLabel)
        end
    elseif vo.appear == 5 then
        local posTb = {
            ccp(100,G_SH-596),
            ccp(G_SW-100,G_SH-596),
            ccp(160,G_SH-776),
            ccp(G_SW-160,G_SH-776),
            ccp(330,G_SH-666),
        }
        -- if G_isIPad(1,2) == 1 then
        --     posTb = {
        --         ccp(100,390),
        --         ccp(G_SW-100,390),
        --         ccp(160,210),
        --         ccp(G_SW-160,210),
        --         ccp(330,320),
        --     }
        -- end
        for i = 1, 5 do
            local cardPic = "acZnjy_icon_p"..(26+i)..".png"
            if i < 5 then
                local diPic = "acZnjy_icon_di"..(26+i)..".png"
                local diSp = G_addSp(cell,posTb[i],diPic,{anchorCcp=ccp(0.5,0.5)})
            end
            local wordCardSp = G_addSp(cell, posTb[i],cardPic,{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=5,callFun=showGiveOrRequireDialog,tag=i})
            local sx = 30
            local sy = 0
            if i==5 then
                sx = 50
                sy=20
            end
            -- 字图的数量
            local wordCardNum = acZnjyVoApi:getWordNumTb5(i)
            local numLabel = GetTTFLabelWrap("x"..wordCardNum, G_getLS(20, 16),CCSizeMake(100,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(ccp(G_getW(wordCardSp) - sx, sy))
            wordCardSp:addChild(numLabel)
        end
    elseif vo.appear == 6 then
        local posTb = {
            ccp(100,G_SH-596),
            ccp(G_SW-100,G_SH-596),
            ccp(160,G_SH-776),
            ccp(G_SW-160,G_SH-776),
            ccp(330,G_SH-666),
        }
        -- if G_isIPad(1,2) == 1 then
        --     posTb = {
        --         ccp(100,390),
        --         ccp(G_SW-100,390),
        --         ccp(160,210),
        --         ccp(G_SW-160,210),
        --         ccp(330,320),
        --     }
        -- end
        for i = 1, 5 do
            local cardPic = "acZnjy_icon_p"..(32+i)..".png"
            if i < 5 then
                local diPic = "acZnjy_icon_di"..(32+i)..".png"
                local diSp = G_addSp(cell,posTb[i],diPic,{anchorCcp=ccp(0.5,0.5)})
            end
            local wordCardSp = G_addSp(cell, posTb[i],cardPic,{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=5,callFun=showGiveOrRequireDialog,tag=i})
            local sx = 30
            local sy = 0
            if i==5 then
                sx = 50
                sy=20
            end
            -- 字图的数量
            local wordCardNum = acZnjyVoApi:getWordNumTb6(i)
            local numLabel = GetTTFLabelWrap("x"..wordCardNum, G_getLS(20, 16),CCSizeMake(100,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(ccp(G_getW(wordCardSp) - sx, sy))
            wordCardSp:addChild(numLabel)
        end
    end

end

-- 文字移动的效果
function acZnjyTab1:showNoticeEffect()
    if acZnjyVoApi:checkCanDraw() == false then
        do return end
    end
    if self.noticeList[self.noticeBeginIndex] == nil then
        
    else
        local clipper = tolua.cast(self.bgLayer:getChildByTag(101),"CCClippingNode")
        if clipper == nil then
            do return end
        end
        local noticeLb = tolua.cast(clipper:getChildByTag(102),"CCLabelTTF")
        if noticeLb == nil then
            do return end
        end
        local msg = self:formatNoticeMsg(self.noticeList[self.noticeBeginIndex])
        noticeLb:setString(msg)
    
        local function onMoveEnd()
            noticeLb:setPosition(ccp(self.noticeBgSize.width/2, -5))
        end
        local moveTo = CCMoveTo:create(1.3,ccp(self.noticeBgSize.width/2, self.noticeBgSize.height + G_getH(noticeLb)))
        local callFunc=CCCallFunc:create(onMoveEnd)
        local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
        noticeLb:runAction(seq)
    end
end

-- 格式换跑马灯的消息
function acZnjyTab1:formatNoticeMsg(noticeObj)
    local playerName = noticeObj[4] or "" -- 玩家名字
    local lotteryTimeStr = G_getDataTimeStr(noticeObj[2]) or "" -- 抽奖时间
    local goldNum = FormatNumber(noticeObj[3]) or 0 -- 钻石数
    return getlocal("ac_znjy_lb18",{playerName, lotteryTimeStr, goldNum}) 
end

-- log
function acZnjyTab1:showLogDialog()

    local function requestCallback(logList)
        local function closeCallback()
            self:updateUI()
        end
        local sd = acZnjyLogDialog:new()
        sd:init(self.layerNum+1,CCSizeMake(530, 740),logList, closeCallback)
    end
    acZnjyVoApi:log(requestCallback)
end

function acZnjyTab1:tick()
    self.refreshNoticeInterval = self.refreshNoticeInterval + 1
    if self.refreshNoticeInterval>=120 then -- 每隔120秒刷新一次notice的数据
        self:refreshLotteryLog()
    end
end

-- 刷新跑马灯数据
function acZnjyTab1:refreshLotteryLog()
    self.refreshNoticeInterval=0
    local canDraw = acZnjyVoApi:checkCanDraw()
    if canDraw == true then
        local function callback(noticeList)
            self.noticeList = noticeList
            if #self.noticeList > 0 then
                self.noticeBg:setVisible(true)
            end
        end
        acZnjyVoApi:lotteryLog(callback)
    end
end

function acZnjyTab1:updateUI()
    local acVo = acZnjyVoApi:getAcVo()
    if acVo ~= nil then
        if self ~= nil and self.tv ~= nil then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acZnjyTab1:dispose()
    if self.noticeTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.noticeTimer)
        self.noticeTimer=nil
    end
    self.noticeIntervals = nil
    self.layerNum = nil
    self.refreshNoticeInterval = nil
    self.tvH = nil
    self.tv = nil
    self.contentBkg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

