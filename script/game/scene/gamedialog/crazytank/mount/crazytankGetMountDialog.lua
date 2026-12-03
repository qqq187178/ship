
--[[
	获取坐骑
]]

local crazytankGetMountDialog = class("crazytankGetMountDialog", smallDialog:new())


function crazytankGetMountDialog:dispose()
    crazytankVoApi:setOneceShowGetMountFreeTip(1)--消除外面免费招募红点提示
    G_rp("public/crazytank/crazytank_mount_get", 1)
    base:removeFromNeedRefresh(self)
    crazytankVoApi:removeShowedDialog(self)
    eventDispatcher:removeEventListener("overADay",self.listener)
    self.listener = nil
    eventDispatcher:removeEventListener("crazytank.mountget.refresh", self.refreshListener)
    self.refreshListener = nil
	self = nil
end

function crazytankGetMountDialog:close()
    eventDispatcher:dispatchEvent("crazytank.mount.refresh", {action = "prop"})
    if self.clickGet then
        eventDispatcher:dispatchEvent("crazytank.mount.refresh", {action = "mount"})
        self.super.close(self)
    else
        self.super.close(self)
    end
end

function crazytankGetMountDialog:ctor(layerNum)
    G_ap("public/crazytank/crazytank_mount_get", 1, true)

    crazytankVoApi:addShowedDialog(self)

    crazytankVoApi:checkMountRecruit()
    self.clickGet = false --领过

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 


    local size = CCSizeMake(546, 750 )
    local titleStr = getlocal("crazytank_mount_get_title")

    local dialogBg, titleLb, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog1(size, {titleStr }, handler(self, self.close), self.layerNum,{addBlackBg = true} )
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()

    --提示
    local strTb, formatTb = {}, {}
    for k = 1, 4 do
        local str = getlocal("crazytank_mount_get_i_" .. k)

        table.insert(strTb, str)
        local format = {}
        table.insert(formatTb, format)
    end

    --提示
    local function showRuleInfo( )
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"

        tipShowSmallDialog:showStrInfo(self.layerNum + 3, true, true, nil, getlocal("dialog_title_prompt"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    end

    local iPx =  G_getPx(titleLb) + G_getW(titleLb) + 50
    G_createBotton(titleLb:getParent(),ccp( iPx ,  G_getPy(titleLb) ),nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
        1, -(self.layerNum - 1) * 20 - 5, 2, nil, ccp(0, 0.5))


    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    --背景
	G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_mount_get_bigbg.png", 
				ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 55), {anchorCcp = ccp(0.5, 1)})

    self:refreshPage()

    self.refreshListener = function (event, data)
        self:refreshProp()
    end
    eventDispatcher:addEventListener("crazytank.mountget.refresh", self.refreshListener)

    -- 跨天加监听事件
    local function listener(event,data)
        crazytankVoApi:checkMountRecruit()
        self:refreshNormalBtn()
        self:refreshHighBtn()      
    end
    self.listener = listener
    if(eventDispatcher:hasEventHandler("overADay",self.listener)==false)then
        eventDispatcher:addEventListener("overADay",self.listener)
    end

    base:addNeedRefresh(self)


end

function crazytankGetMountDialog:refreshProp()
    if self.propBg then self.propBg:removeFromParentAndCleanup(true) end

    local onClickAdd = function()
        crazytankVoApi:openShopDialog(self.layerNum + 1)
    end
    local propBg = G_addScale9Sp2(self.node, ccp(40, -15), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(120, 30), { layerNum = self.layerNum, callFun = onClickAdd, clickWait=true,anchorCcp = ccp(0, 0.5)})
    G_addSp3(propBg, ccp(0, G_getH(propBg) * 0.5 + 1), "crazytank_p10.png", { scale = 0.45, anchorCcp = ccp(0.5, 0.5)})

    --数量
    local propNum = crazytankVoApi:getPropNum("p10")
    G_addLb(propBg, ccp(G_getW(propBg) * 0.5 + 5 , G_getH(propBg) * 0.5), propNum, 22, {anchorCcp = ccp(0.5, 0.5)})
    --加号
    G_addSp3(propBg, ccp(G_getW(propBg) - 2, G_getH(propBg) * 0.5 ), "crazytank_addres.png", { anchorCcp = ccp(1, 0.5)})

    self.propBg = propBg
end

--刷新普通按钮
function crazytankGetMountDialog:refreshNormalBtn()
    if self.normalBtn then self.normalBtn:removeFromParentAndCleanup(true) end

    self.freeTimeLb = nil

    local normal = crazytankVoApi:getMountNormalRecruit()
    local btnPy = - 580
    --合金币刷新
    local function onClickRe()
        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 215 then
            crazyTankGuideMgr:endNewGuid()
        end

        if self.isAction then return end
        local sureFunc = function()
            local free = nil
            if normal.status == 1 then
                free = true
            else
                local haveNum = crazytankVoApi:getR1()
                if haveNum < normal.pay then --刷新道具数量不够
                    local tipStr = getlocal("activity_newTech_pNotEnought")
                    --飘字
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                            tipStr, 28)
                    return
                end                
            end

            
            --去刷新
            crazytankVoApi:sockRequest("mount.gain", {method = 1, free = free }, function (...)
                local tipStr = getlocal("refreshSucc")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)            

                if normal.status == 2 then
                    crazytankVoApi:consumeRes("r1", normal.pay)
                end
                
                self:playCardAction( handler(self, self.refreshPage))

                eventDispatcher:dispatchEvent("crazytank.mount.refresh", {action = "prop"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
            end)
        end

        if self.needAsk then  --弹窗 
            local refTipStr = getlocal("crazytank_mount_refark")
            -- G_dailyConfirm("mount.get.ref", refTipStr, sureFunc, self.layerNum+1)
            smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
                    CCRect(168, 86, 10, 10), sureFunc, getlocal("dialog_title_prompt"), refTipStr, nil, self.layerNum + 1)

        else
            sureFunc()
        end
    end
    local btn1 = G_createBotton(self.node, ccp( G_getW(self.bgLayer) * 0.25 , btnPy ), nil, "crazytank_mount_get1.png", "crazytank_mount_get_down1.png", "crazytank_mount_get1.png", onClickRe, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     

    if normal.status == 1 then --免费
        G_addLb(btn1, ccp(G_getW(btn1) * 0.5, G_getH(btn1) * 0.5 ), getlocal("daily_lotto_tip_2"), 
                G_getLS(30,25),  {fColor = G_ColorBlack ,anchorCcp = ccp(0.5, 0.5)})
    else 
        G_addLb(btn1, ccp(G_getW(btn1) * 0.5, 15 ), getlocal("crazytank_mount_get_rn"), G_getLS(19,19),  {fColor = ccc3(0,0,0),anchorCcp = ccp(0.5, 0.5)})

        local r1Sp = G_addSp3(btn1, ccp( G_getW(btn1) * 0.5 - 5, G_getH(btn1) - 12 ), "commonPropIcon_crazytank_p2.png", {  anchorCcp = ccp(1, 0.5), scale = 0.35})
        --数量
        G_addLb(btn1, ccp( G_getPx(r1Sp) + 5 , G_getH(btn1) - 12 ), normal.pay, G_getLS(18,18),  { bold = true, anchorCcp = ccp(0, 0.5)})

        if normal.status == 0 then --今天剩余次数为0
            btn1:setEnabled(false)
        end

        if normal.status == 2 then
            local timeStr = getlocal("crazytank_mount_get_time", {G_formatActiveDate(normal.lefttime)})
            --倒计时
            self.freeTimeLb = G_addLb(btn1, ccp( G_getW(btn1) * 0.5, 70), timeStr, 
                                    G_getLS(20,18),  { fColor = ccc3(243,178,25),  bold = true, anchorCcp = ccp(0.5, 0.5)})
        end
    end

    --剩余次数
    local leftStr = getlocal("lastGetNum", {normal.residue})
    G_addLb(btn1, ccp( G_getW(btn1) * 0.5, - 23), leftStr, G_getLS(20,20),  { bold = true, fColor = G_ColorGray2, anchorCcp = ccp(0.5, 0.5)})

    self.normalBtn = btn1

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 214 then
        crazyTankGuideMgr:setGuideStepField(215, btn1)
        crazyTankGuideMgr:toNextStep()
    end
end

function crazytankGetMountDialog:refreshFreeTime()
    if self.freeTimeLb then
        local normal = crazytankVoApi:getMountNormalRecruit()
        if normal.status == 2 then --倒计时
            local timeStr = getlocal("crazytank_mount_get_time", {G_formatActiveDate(normal.lefttime)})
            self.freeTimeLb:setString(timeStr)
        else
            self:refreshNormalBtn()
        end
    end
end

function crazytankGetMountDialog:refreshHighBtn()
    if self.highBtn then self.highBtn:removeFromParentAndCleanup(true) end

    local high = crazytankVoApi:getMountHighRecruit()

    local btnPy = - 580
    --军费刷新
    local function onClickRe2()
        if self.isAction then return end

        local sureFunc = function()
            local haveNum = crazytankVoApi:getB1()
            if haveNum < high.pay then --刷新道具数量不够
                local tipStr = getlocal("activity_newTech_pNotEnought")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)
                return
            end
            --去刷新
            crazytankVoApi:sockRequest("mount.gain", {method = 2}, function (...)
                --自己扣下军费
                -- playerVoApi:setB1((crazytankVoApi:getB1() - high.pay))

                local tipStr = getlocal("refreshSucc")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)            

                self:playCardAction( handler(self, self.refreshPage) )
      
                eventDispatcher:dispatchEvent("crazytank.mount.refresh", {action = "prop"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
            end)
        end

        if self.needAsk then  --弹窗 
            local refTipStr = getlocal("crazytank_mount_refark")
            -- G_dailyConfirm("mount.get.ref", refTipStr, sureFunc, self.layerNum+1)

            smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
                    CCRect(168, 86, 10, 10), sureFunc, getlocal("dialog_title_prompt"), refTipStr, nil, self.layerNum + 1)

        else
            sureFunc()
        end
    end
    local btn2 = G_createBotton(self.node, ccp(G_getW(self.bgLayer) * 0.75 , btnPy ), nil, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", onClickRe2, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     
    G_addLb(btn2, ccp(G_getW(btn2) * 0.5, 15 ), getlocal("crazytank_mount_get_rs"), G_getLS(19,19),  {fColor = ccc3(0,0,0), anchorCcp = ccp(0.5, 0.5)})
    local b1Sp = G_addSp3(btn2, ccp( G_getW(btn2) * 0.5 - 5, G_getH(btn2) - 12 ), "commonPropIcon_crazytank_p1.png", {anchorCcp = ccp(1, 0.5), scale = 0.35})
    --数量
    G_addLb(btn2, ccp( G_getPx(b1Sp) + 5 , G_getH(btn2) - 12 ), high.pay, G_getLS(18,18),  {bold = true, anchorCcp = ccp(0, 0.5)})
    --剩余次数
    local leftStr2 = getlocal("lastGetNum", {high.residue})
    G_addLb(btn2, ccp( G_getW(btn2) * 0.5, - 23), leftStr2, G_getLS(20,20),  { bold = true, fColor = G_ColorGray2, anchorCcp = ccp(0.5, 0.5)})

    if high.status == 0 then --今天剩余次数为0
        btn2:setEnabled(false)
    end

    self.highBtn = btn2
end

function crazytankGetMountDialog:refreshPage()
    self.propBg = nil
    self.highBtn = nil
    self.normalBtn = nil
    self.mountList =  {}
    self.mountNameList =  {}

    if not self.node then
        self.node = CCNode:create()
        self.bgLayer:addChild(self.node, 1)
        self.node:setPosition(0, G_getH(self.bgLayer) - 62)
    end
    self.node:removeAllChildrenWithCleanup(true)

    --招募道具
    self:refreshProp() 

    do --获取概率
        local getLb = G_addLb(self.node, ccp(G_getW(self.bgLayer) - 30, -15 ), getlocal("crazytank_mount_get_prob"),
                                G_getLS(20, 20), { bold = true, fColor = ccc3(229,125,3),  anchorCcp = ccp(1, 0.5)})
        local onClickProb = function()
            crazytankVoApi:openMountProbDialog(self.layerNum + 1)
        end

        G_addScale9Sp2(getLb, ccp( G_getW(getLb) * 0.5, G_getH(getLb) * 0.5 ), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
                            CCSizeMake(G_getW(getLb) * 1.5, G_getH(getLb) * 2), { opacity = 0,  clickWait=true,layerNum = self.layerNum,  anchorCcp = ccp(0.5, 0.5), callFun = onClickProb})  

    end


    --神秘将领
    local arkBg = G_addSp3(self.node, ccp(80, -450), "crazytank_mount_get_arkbg.png", {anchorCcp = ccp(0.5, 0.5)})
    G_addSp3(arkBg, ccp(G_getW(arkBg) * 0.5, G_getH(arkBg) * 0.5), "crazytank_mount_get_ark.png", {anchorCcp = ccp(0.5, 0.5)})
    

    G_addLb(self.node, ccp( G_getPx(arkBg) + G_getW(arkBg) * 0.5 + 20, G_getPy(arkBg) + 15 ), 
            getlocal("crazytank_mount_get_super"), G_getLS(20,20),  {anchorCcp = ccp(0, 0.5)})
    --进度条
    local proTag = 101
    local bgTag = 1001
    AddProgramTimer(self.node, ccp(300, G_getPy(arkBg) - 15),
            proTag, 25, " ", "crazytank_mount_get_progressbg.png", "crazytank_mount_get_progress.png", bgTag, 1, 1, nil, nil, 20)
    local prog = self.node:getChildByTag(proTag)
    prog = tolua.cast(prog, "CCProgressTimer")
    local bigWin = crazytankVoApi:getMountBigPercent()
    prog:setPercentage(bigWin.percent)
    local proLb = tolua.cast(prog:getChildByTag(25), "CCLabelTTF")
    proLb:setColor(ccc3(220, 220, 220))
    proLb:setString( bigWin.current .. "/" .. bigWin.max)


    self:refreshMount()

    self:refreshNormalBtn()
    self:refreshHighBtn()
end

--刷新坐骑显示
function crazytankGetMountDialog:refreshMount()
    local list = crazytankVoApi:getMountRecruitList()
    self.needAsk = false
    --三个将领
    if self.mountList and next(self.mountList) then
        for _, nodeTb in pairs(self.mountList) do
            nodeTb.headNode:removeFromParentAndCleanup(true)
        end
    end

    local isize = 160
    local itemSpace = 10
    local firstPosX = G_getCenterSx( G_getW(self.bgLayer), isize, 3, itemSpace) 
    local iconY = -230
    for index = 1, 3 do
        local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2

        local headNode = CCNode:create()
        headNode:setPosition(px, iconY)
        self.node:addChild(headNode )

        local headBg = G_addSp3(headNode, ccp(0, 0), "crazytank_mount_get_iconbg.png", {anchorCcp = ccp(0.5, 0.5)})
        local id = list[index]
        if id and id ~= 0 then
            self:createMountHead(id, headBg, index)
            self:createMountName(id, headBg, index)
        end
        self.mountList[index] = {}
        self.mountList[index].headNode = headNode
        self.mountList[index].headBg = headBg
    end
end

function crazytankGetMountDialog:createMountName(id, headBg, index)
    if self.mountNameList[index] then
        self.mountNameList[index]:removeFromParentAndCleanup(true)
    end
    id = math.abs(id)
    local mountInfo = crazytankVoApi:getMountCfgById(id)
    --名字
    local nameBgScale = 1.2
    local nameBg = G_addSp3(self.node, ccp(G_getPx(headBg:getParent()), G_getPy(headBg:getParent()) - G_getH(headBg) * 0.5 -15), "crazytank_name_bg.png", { anchorCcp = ccp(0.5, 1)})
    nameBg:setScale(nameBgScale)
    local nameStr = crazytankVoApi:getMountNameStr(id)
    local nameLb = G_addWrapLb2(nameBg, ccp( G_getW(nameBg) * 0.5, G_getH(nameBg) * 0.5), nameStr,  G_getLS(19, 19), G_getW(nameBg) + 20 ,{ lbType = "center", anchorCcp = ccp(0.5, 0.5) })
    nameLb:setScale(1/ nameBgScale)
    nameLb:setColor(crazytankVoApi.ecolor[mountInfo.ra])

    self.mountNameList[index] = nameBg

end

--创建头像
function crazytankGetMountDialog:createMountHead(id, headBg, index)
    if self.mountList[index] and self.mountList[index].headBg then
        self.mountList[index].headBg:removeAllChildrenWithCleanup(true)
    end

    local canGet = false --能领取？
    if id > 0 then
        canGet = true
    end
    id = math.abs(id)
    local mountInfo = crazytankVoApi:getMountCfgById(id)

    local onClickGet = function()
        if not canGet then return end 
        if self.isAction then return end

        --达到上限
        local slotData = crazytankVoApi:getMountSlot()
        if slotData.unlocknum == crazytankVoApi:getMountGetMax() then
            local tipStr = getlocal("crazytank_mount_slotfull")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    tipStr, 28)
            return
        end

        local getInfo = {}
              getInfo.id = id
              getInfo.pay = mountInfo.cost.p10
              getInfo.ra = mountInfo.ra

        crazytankVoApi:openMountAskDialog(self.layerNum + 1, getInfo, function()
            crazytankVoApi:sockRequest("mount.buy", {id = index }, function (...)
                local tipStr = getlocal("crazytank_mount_get_succ")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)            

                --扣掉道具
                crazytankVoApi:consumeProp("p10", mountInfo.cost.p10)

                self:refreshPage()
                eventDispatcher:dispatchEvent("crazytank.mount.refresh", {action = "prop"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                self.clickGet = true

                local mount = crazytankVoApi:getMountData()
                local m = mount.m or {}
                local sn = #m
                if sn > 0 then
                    local mountId = m[sn][1]
                    crazytankVoApi:sendChatAnnouncement(3, {mountId = mountId})
                end                
            end)
        end)
    end
    --头像
    local qualityPic = "crazytank_mount_r" .. mountInfo.ra .. ".png"
    G_addSp3(headBg,  getCenterPoint(headBg), qualityPic, { anchorCcp = ccp(0.5, 0.5)})

    local headPic = "crazytank_mount_head" .. id .. ".png"
    local headSp = G_addSp3(headBg,  getCenterPoint(headBg), headPic, { layerNum = self.layerNum,  clickWait=true,callFun = onClickGet, anchorCcp = ccp(0.5, 0.5)})


    --支付数量
    local propBg = G_addScale9Sp2(headBg, ccp(G_getW(headBg)* 0.5 + 10 , 30), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(100, 30), { opacity = 170, clickWait=true, anchorCcp = ccp(0.5, 0.5)})
    G_addSp3(propBg, ccp(0, G_getH(propBg) * 0.5 + 1), "crazytank_p10.png", { scale = 0.45, anchorCcp = ccp(0.5, 0.5)})

    --数量
    local propNum = mountInfo.cost.p10
    G_addLb(propBg, ccp(G_getW(propBg) * 0.5 + 5 , G_getH(propBg) * 0.5), propNum, 22, {anchorCcp = ccp(0.5, 0.5)})

    if canGet and mountInfo.ra > 4 then
        self.needAsk = true
    end

    if not canGet then --领取过
        G_addScale9Sp2(headBg, getCenterPoint(headBg), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
            CCSizeMake(G_getW(headBg), G_getH(headBg)), { opacity = 200, anchorCcp = ccp(0.5, 0.5)})

        local buySp = G_addSp3(headBg, ccp(G_getW(headBg)* 0.5, G_getH(headBg) * 0.5 - 5 ), "crazytank_circle_flagbg.png",
                        {anchorCcp = ccp(0.5, 0.5)})
        G_addLb(buySp, ccp(G_getW(buySp) * 0.5, G_getH(buySp) * 0.5), getlocal("crazytank_mount_isget"), 20, 
                        { rotate = -23, bold = true, anchorCcp = ccp(0.5, 0.5)})
    end
end


--倒计时
function crazytankGetMountDialog:tick()
    self:refreshFreeTime()

end

--播放翻卡动画
function crazytankGetMountDialog:playCardAction( callback )
    self.isAction = true
    local list = crazytankVoApi:getMountRecruitList()
    for index, nodeTb in ipairs(self.mountList) do
        local id = list[index]
        local headBg = nodeTb.headBg
        local headNode = nodeTb.headNode
        do --特效
            -- local anctionSp = G_addSp3(headNode:getParent(), ccp(headNode:getPosition()) , "crazytank_mount_getani1.png", { zorder = 10, anchorCcp = ccp(0.5, 0.5)})
            -- G_setBlendFunc(anctionSp, GL_SRC_ALPHA, GL_ONE)
            -- local sArr = CCArray:create()
            -- for kk = 1, 10 do
            --     local nameStr = "crazytank_mount_getani"..kk..".png"
            --     local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            --     sArr:addObject(frame)
            -- end
            -- local animation = CCAnimation:createWithSpriteFrames(sArr)
            -- animation:setDelayPerUnit(0.1)

            -- local arr = CCArray:create()
            -- arr:addObject(CCAnimate:create(animation))
            -- arr:addObject(CCCallFunc:create(function()
            --      anctionSp:removeFromParentAndCleanup(true)
            -- end)) 
            -- anctionSp:runAction(CCSequence:create(arr))
        end


        --缩放
        do
            local angleZ = -90
            local arr = CCArray:create()
            arr:addObject(CCDelayTime:create(0.5))
            arr:addObject(CCOrbitCamera:create(0.25, 1, 0, 0, angleZ,0,0))
            arr:addObject(CCCallFunc:create(function()
                 self:createMountHead(id, headBg, index)
                 self:createMountName(id, headBg, index)
                 headNode:setScaleX(-1)
            end)) 
            arr:addObject(CCOrbitCamera:create(0.25, 1, 0, angleZ, -(180+angleZ),0,0))
            
            headNode:runAction(CCSequence:create(arr)  )
        end

        --缩放
        do
            local arr = CCArray:create()
            arr:addObject(CCDelayTime:create(0.5))
            arr:addObject(CCScaleTo:create(0.34, 1.25))    
            arr:addObject(CCScaleTo:create(0.16, 1))  
            arr:addObject(CCDelayTime:create(0.11))
            arr:addObject(CCCallFunc:create(function()
                if callback then
                    callback()
                end 
                self.isAction = false 
            end)) 
            headBg:runAction(CCSequence:create(arr)  )
        end
        
        --glow动画
        -- do 
        --     local mountInfo = crazytankVoApi:getMountCfgById(id)
        --     local pic = "crazytank_mount_get_q" ..mountInfo.ra ..".png"
        --     local glowSp = G_addSp3(headNode:getParent(), ccp(headNode:getPosition()) , pic, { zorder = 10, anchorCcp = ccp(0.5, 0.5)})
        --     glowSp:setVisible(false)

        --     local arr = CCArray:create()
        --     arr:addObject(CCDelayTime:create(1))
        --     arr:addObject(CCCallFunc:create(function()
        --           glowSp:setVisible(true)
        --     end)) 
        --     arr:addObject(CCFadeOut:create(1)) 
        --     arr:addObject(CCCallFunc:create(function()
        --         glowSp:removeFromParentAndCleanup(true)
        --         if callback then
        --             callback()
        --         end 
        --         self.isAction = false               
        --     end)) 

        --     glowSp:runAction(CCSequence:create(arr)  )
        -- end
    end
end

return crazytankGetMountDialog