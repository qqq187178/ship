-- 下水试航 评分奖励弹板 acXsshScoreRewardSD
acXsshScoreRewardSD=newSmallDialog:new()

function acXsshScoreRewardSD:new(closeCallFunc)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.callBack = closeCallFunc

	return nc
end

function acXsshScoreRewardSD:disposeOther()

end

function acXsshScoreRewardSD:initContent()
    local btnY = 50
    -- 一键领取按钮
    local function getAllReward()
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

        -- 没有能领的奖励
        if acXsshVoApi:hasScoreR() == false then
            G_showTipsDialog(getlocal("resourceWar_lb40"))
            do return end
        end

        local function getCallback()
            self:updateUI()
            if self.callBack then
                self.callBack()
            end
        end
        acXsshVoApi:getScoreR(nil, getCallback)
    end
    local btn_getAll = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("activity_fqdzz_one_key_reward"), "newUI_btn6.png", "newUI_btn6.png", getAllReward, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=7, scale=1, fsize=G_getLS(20, 18)})

    local tvY = btnY*2
    local tvH = self.dialogHeight - 55 - tvY
    self.rList = acXsshVoApi:getScoreRewardData() -- 任务数据

    local cellHeight = 145
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.rList, {childNum = 3, touchNum=5})

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBot=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acXsshScoreRewardSD:tvHandler(cell,idx,cellH)
    local rInfo=self.rList[idx + 1]
    local rCfg = rInfo.cfg
    local rFlag = rInfo.rFlag
    local rIndex = rInfo.index
    local curScore = acXsshVoApi:getAcScore()

    local backSprite = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH), "newUI_bkg6.png", CCRect(14, 14, 2, 2), CCSizeMake(self.dialogWidth-15, cellH-5), {anchorCcp=ccp(0.5,1), childNum=0})
    -- 标题
    local titleBg = G_addSp(backSprite, ccp(0, G_getH(backSprite)), "newUI_taskTitleBg.png", {anchorCcp=ccp(0,1), childNum=0})
    local titleStr = getlocal("ac_xssh_score", {math.min(curScore, rCfg.score), rCfg.score})
    G_addLb(titleBg, ccp(10, G_getH(titleBg)/2), titleStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    -- 奖励
    local iconSize = 80
    local iconY = 10 + iconSize/2
    local beginX = 20 + iconSize/2
    local rTb = FormatItem(rCfg.prop, nil, true)
    for k, v in pairs(rTb) do
        local icon,iconScale = G_getItemIcon(v,iconSize,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(ccp(beginX + (k-1)*(iconSize+10), iconY))
        cell:addChild(icon, 1)

        if v.type=="p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-4)
        end

        local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(ccp(icon:getPositionX()+iconSize/2-5, icon:getPositionY()-iconSize/2+5))
        cell:addChild(numLabel, 2)
    end

    -- 领取按钮
    local function btnTouch(tag, obj)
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

        local flag = acXsshVoApi:getScoreRFlag(tag)
        local cScore = acXsshVoApi:getAcScore()
        if flag == 1 then
        else
            if cScore >= rCfg.score then
                local function getCallback()
                    self:updateUI()
                    if self.callBack then
                        self.callBack()
                    end
                end
                acXsshVoApi:getScoreR(tag, getCallback)
            else
                G_goToDialog("px", self.layerNum + 1, true)
                self:close()
            end
        end
        
    end

    local btnPic = "newUI_btn5.png"
    local btnStr = getlocal("activity_heartOfIron_goto")
    if curScore >= rCfg.score then
        btnPic = "newUI_btn6.png"
        if rFlag == 1 then
            btnStr = getlocal("activity_hadReward")
        else
            btnStr = getlocal("daily_scene_get")
        end
    end

    local btnR = G_addBtn(backSprite, self.layerNum, ccp(G_getW(backSprite)-90, 52), btnStr, btnPic, btnPic, btnTouch, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, scale=0.9, fsize=G_getLS(20, 18)/0.9, tag=rIndex})
    
    btnR:setEnabled(rFlag ~= 1)
end

function acXsshScoreRewardSD:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        if self ~= nil and self.tv ~= nil then
            self.rList = acXsshVoApi:getScoreRewardData()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end