-- 下水试航 页签一：任务
acXsshTab1=commonDialog:new()

function acXsshTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acXsshTab1:dispose()
    G_rj("public/acXssh/ac_xssh_bkg1.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acXsshTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    -- banner
    self.topBg = G_addSp_noPlist(self.bgLayer, "public/acXssh/ac_xssh_bkg1.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    local topForbid = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, self.topBg:getPositionY() - G_getH(self.topBg)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_getH(self.topBg)), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=4})

    local sy=G_SH-185
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = ""
    local vo=acXsshVoApi:getAcVo()
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	end

    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=1,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=1})

    -- i
    local rankCfg = acXsshVoApi:getAcCfg("ranking")
    local rankNeed = rankCfg[#rankCfg].need1
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 31, sy), 3, "ac_xssh_info", {childNum=1, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {rankNeed}}})

    -- 试航评分
    local scoreNum = acXsshVoApi:getAcScore()
    local scoreBg = G_addSp(self.topBg, ccp(G_getW(self.topBg), 230), "ac_xssh_scoreBg.png", {anchorCcp=ccp(1, 0.5), childNum=1})
    local lbY = G_getH(scoreBg)/2
    local lbX = G_getW(scoreBg) - G_getLS(85,60)
    local scoreDesc = G_addWrapLb(scoreBg, ccp(G_getW(scoreBg)-120, lbY), getlocal("ac_xssh_scoreDesc"), G_getLS(20, 16), 100, {anchorCcp=ccp(1,0.5), childNum=2, lbType="right"})
    self.scoreLb = G_addLb(scoreBg, ccp(lbX, lbY), scoreNum, G_getLS(40, 30), {anchorCcp=ccp(0.5, 0.5),childNum=2,boldFlag=true})
    self.scoreLb:setColor(ccc3(255, 250, 174))
    self.scoreLb:setRotationX(10)

    G_addOneEff(scoreBg, ccp(G_getW(scoreBg)+16, G_getH(scoreBg)/2), 9, "ac_xssh_scoreEff_", {startIdx=0,scale=1,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}, noTouch=true,childNum=1,anchorCcp=ccp(1, 0.5)})

    -- 宝箱
    local function showScoreRewardSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function closeCallFunc()
            local hasScoreR = acXsshVoApi:hasScoreR()

            if self.boxRP and G_isNull(self.boxRP) == false then
                self.boxRP:setVisible(hasScoreR == true)
            end
            if self.boxEff and G_isNull(self.boxEff) == false then
                self.boxEff:setVisible(hasScoreR == true)
            end
        end
        acXsshVoApi:showScoreSD(self.layerNum+1, closeCallFunc)
    end
    local rBox = G_addSp(self.topBg, ccp(G_getW(self.topBg), 22), "ac_xssh_scoreBox.png", {anchorCcp=ccp(1, 0), childNum=1, layerNum=self.layerNum, touchNum=5, callFun=showScoreRewardSD})
    G_addWrapLb(rBox, ccp(G_getW(rBox)/2, 10), getlocal("ac_xssh_rTitle"), 16, G_getW(rBox), {anchorCcp=ccp(0.5,0.5), childNum=4, lbType="center", fColor=ccc3(255, 250, 174)})

    self.boxRP = G_addSp(rBox, ccp(G_getW(rBox)-10, G_getH(rBox)-10), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, noTouch=true})
    local hasScoreR = acXsshVoApi:hasScoreR()

    self.boxEff = G_addOneEff(rBox, ccp(G_getW(rBox)/2, 31), 9, "ac_xssh_boxEff_", {startIdx=0,scale=1,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}, noTouch=true,childNum=3})
    self.boxRP:setVisible(hasScoreR == true)
    self.boxEff:setVisible(hasScoreR == true)

    self:initTableView()

    return self.bgLayer
end

function acXsshTab1:initTableView()
    local tvY = 10
    local tvH = self.topBg:getPositionY() - G_getH(self.topBg) - 5 - tvY
    self.allTaskList = acXsshVoApi:getAllTaskInfo() -- 任务数据

    local cellHeight = 125
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.allTaskList, {childNum = 3, touchNum=3})
end

function acXsshTab1:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.cfg
    local taskKey = allInfo.tKey
    local descLbX = 24
    local descW = 425
    local btnPosX = 530

    local backSprite = G_addSp(cell, ccp(G_SW/2, cellH), "ac_xssh_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    local bkgW=backSprite:getContentSize().width
    local bkgH=backSprite:getContentSize().height
    local btnX = bkgW - 90
    local btnPic1,btnDownPic1 = "newUI_btn5.png", "newUI_btn5.png"

    -- 捐赠任务
	if taskKey == "dn" then
        local taskInfo = acXsshVoApi:getDTaskInfo()
        local taskName = getlocal("ac_xssh_task_"..taskKey..(idx+1), {cfg.score})
        G_addWrapLb(backSprite, ccp(descLbX, bkgH*0.5), taskName, 20, descW, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"})

        local function donateFunc(tag, obj)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if acXsshVoApi:isRewardTime(true) == true then
                do return end
            end

            local tempCfg = acXsshVoApi:getAcCfg("dtask")[tag]
            local resKey = tempCfg.par1
            local donateNum = acXsshVoApi:getDTaskInfo()[resKey] or 0
            local limit = tempCfg.time
            local eachCost = tempCfg.par2
            local leftN = math.max(0, limit-donateNum)

            local costInfo = {u={}}
            costInfo.u[resKey] = eachCost
            local costFormat = FormatItem(costInfo)[1]

            if donateNum >= limit then -- 剩余捐献次数不足
                G_showTipsDialog(getlocal("backstage30815"))
                do return end
            end
            
            -- 资源不够
            local ownNum = playerVoApi:getResByType(resKey)
            if ownNum < eachCost then
                G_showTipsDialog(getlocal("notenoughprop"))
                do return end
            end
            
            local function selectCallBack(donateTime)
                local totalCost = donateTime * eachCost

                local function requestCallBack()
                    -- 资源刷新
                    playerVoApi:useResNum(resKey, totalCost)
                    -- 界面刷新
                    self:updateUI()
                    -- 捐献特效
                    G_addOneEff(self.bgLayer, ccp(269, G_SH-352), 9, "ac_xssh_d"..tag.."Eff_", {startIdx=0,scale=2,isOne=true,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}, noTouch=true,childNum=1,anchorCcp=ccp(0.5, 0.5)})
                end

                local function donateFunc()
                    acXsshVoApi:donate(resKey, donateTime, requestCallBack)
                end

                if resKey == "gems" then
                    G_checkGem(totalCost,getlocal("championshipWar_second_tip_des",{totalCost}),self.layerNum+1,donateFunc)
                else
                    donateFunc()
                end
            end
     
            local selectMax = math.min(math.floor(ownNum/eachCost), leftN)
            require "luascript/script/game/scene/gamedialog/activityAndNote/acCskfExchangeSD"
            local td = acCskfExchangeSD:new(selectCallBack, costFormat, costFormat, eachCost)
            local params = {layerNum = self.layerNum+1, titleStr = getlocal("donateBorderTitle"), width = 540, height = 512, noTouch = true, selectMax=selectMax, maxCanBuyNum=leftN, cfgLimitNum=limit, exchangeType="xssh", dataTb={}}
            params.btnStr = getlocal("confirm")
            td:init(params)
        end
        -- 捐赠按钮
        local limitTime=cfg.time
        local costInfo = {u={}}
        costInfo.u[cfg.par1] = cfg.par2
        local resFormat = FormatItem(costInfo)[1]
        local btn_d = G_addBtn(backSprite, self.layerNum, ccp(btnPosX, bkgH/2), "", btnPic1,btnDownPic1, donateFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=2, tag=(idx+1), scale=0.9})
        -- 消耗资源数量
        local iconSize = 40
        local nodew = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5, 0.5))
        costNode:setPosition(getCenterPoint(btn_d))
        btn_d:addChild(costNode, 1)

        local coinIcon = G_getItemIcon(resFormat, iconSize, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        coinIcon:setAnchorPoint(ccp(0, 0.5))
        coinIcon:setPosition(nodew, 0)
        costNode:addChild(coinIcon, 1)
        nodew = nodew + iconSize + 5

        local isEnough = true

        local numLb = G_addLb(costNode, ccp(nodew, 0), FormatNumber(resFormat.num), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodew = nodew + G_getW(numLb)
        if resFormat.type == "u" then
            local ownNum = playerVoApi:getResByType(resFormat.key)
            if ownNum < resFormat.num then
                isEnough = false
                numLb:setColor(G_ColorRed)
            end
        end
        costNode:setContentSize(CCSizeMake(nodew,1))

        -- 剩余次数
        local donateTime = taskInfo[resFormat.key] or 0
        local ln = math.max(0, limitTime-donateTime)
        G_addLb(btn_d, ccp(G_getW(btn_d)/2, G_getH(btn_d)+5), getlocal("ac_xssh_donateLimit", {ln, limitTime}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=1})

        if ln <= 0 or isEnough == false then
            btn_d:setEnabled(false)
        end

    else

        -- 普通任务
        local taskName = getlocal("ac_xssh_task_"..taskKey, {cfg.par1, cfg.score}) -- 任务描述
        local taskNameLb = G_addWrapLb(backSprite, ccp(descLbX, bkgH*0.5), taskName, 20, descW, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"})
        -- 前往按钮
        local function listBtnCallback()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            if acXsshVoApi:isRewardTime(true) == true then
                do return end
            end
    
            G_goToDialog(taskKey, self.layerNum + 1, true)
        end
        local btnPosY = bkgH/2
        G_addBtn(backSprite, self.layerNum, ccp(btnPosX, btnPosY), getlocal("activity_heartOfIron_goto"), btnPic1,btnDownPic1, listBtnCallback, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=2})
    end
end

function acXsshTab1:updateUI()
    local acVo = acXsshVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            if self ~= nil and self.tv ~= nil then
                self.allTaskList = acXsshVoApi:getAllTaskInfo()
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                
            end

            if self.scoreLb and G_isNull(self.scoreLb) == false then
                self.scoreLb:setString(acXsshVoApi:getAcScore())
            end

            local hasScoreR = acXsshVoApi:hasScoreR()

            if self.boxRP and G_isNull(self.boxRP) == false then
                self.boxRP:setVisible(hasScoreR == true)
            end

            if self.boxEff and G_isNull(self.boxEff) == false then
                self.boxEff:setVisible(hasScoreR == true)
            end
        end
    end

end

function acXsshTab1:tick()
end
