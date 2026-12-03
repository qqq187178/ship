-- 礼花工坊 大工坊等级奖励弹板
acLhgfMainRewardSD=newSmallDialog:new()

function acLhgfMainRewardSD:new(rewardCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.rewardCallBack = rewardCallBack
    
	return nc
end


function acLhgfMainRewardSD:disposeOther()
    if self.rewardCallBack then
        self.rewardCallBack()
    end
end

function acLhgfMainRewardSD:initOtherParams(params)

end

function acLhgfMainRewardSD:sortReward()


end

function acLhgfMainRewardSD:initContent()

    local mainLvCfg = acLhgfVoApi:getAcCfg("headquarter")
    self.mainLvCfg = mainLvCfg
    self.vipFlag = acLhgfVoApi:getMaxUnlockPri() -- 特权解锁状态

    self.rewardData = mainLvCfg
    
    local btnY = 78

    -- 领奖、特权
    local btn1X = self.dialogWidth/2
    local function btnTouch(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 特权界面
            acLhgfVoApi:showChargeDialog(self.layerNum+1)
            self:close()
        elseif tag == 2 then -- 批量领取
            local ids = acLhgfVoApi:getAllRewardCanGet()
            if ids and SizeOfTable(ids) > 0 then
                local function getCallBack()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        local recordPoint=self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                    end
                end

                acLhgfVoApi:getLvReward_batch(ids, getCallBack)
            else
                G_showTipsDialog(getlocal("towerDefence_lbHook_noReward"))
            end
        end

    end
    if self.vipFlag <= 0 then
        btn1X = self.dialogWidth/2 - 110

        G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2 + 110, btnY), getlocal("unlock_privilege"), "newUI_btn5.png", "newUI_btn5.png", btnTouch, {touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=1})
    end

    G_addBtn(self.bgLayer, self.layerNum, ccp(btn1X, btnY), getlocal("activity_fqdzz_one_key_reward"), "newUI_btn6.png", "newUI_btn6.png", btnTouch, {touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=2})

    self.cellHight = 130
    local function callBack(...)
        return self:eventHandler(...)
    end
    local tvY = 150
    local tvH = self.dialogHeight - tvY - 50

    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)
end

function acLhgfMainRewardSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.rewardData
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.dialogWidth, self.cellHight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local facCfg = self.mainLvCfg[idx+1]
        local mainLv = facCfg.lv
        local rGetFlag = acLhgfVoApi:getLvRewardFlag(mainLv) -- 0 条件不够 1 可领取 2 已领取
        local bgW, bgH = self.dialogWidth - 15, self.cellHight - 5
        local r_common = FormatItem(facCfg.reward1, nil, true) or {}
        local r_vip = FormatItem(facCfg.reward2, nil, true) or {}
        local iconW = 80
        local iconSpace = 17
        local iconBeginX1 = (263-(iconW+iconSpace)*SizeOfTable(r_common)+iconSpace)/2
        local iconBeginX2 = (260-(iconW+iconSpace)*SizeOfTable(r_vip)+iconSpace)/2 + 263

        -- 背景
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHight), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(bgW, bgH), {anchorCcp=ccp(0.5, 1)})
        -- 标题
        local titleBg = G_addSp(cellBg,ccp(bgW/2, bgH),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5, 1), noTouch=true})
        G_addLb(titleBg, getCenterPoint(titleBg),G_LV()..mainLv,20,{anchorCcp=ccp(0.5, 0.5)})
        -- 普通奖励
        local iconY = (bgH - G_getH(titleBg) - iconW)/2 + iconW/2
        G_addSp(cellBg,ccp(bgW/2, iconY),"ac_lhgf_line.png",{anchorCcp=ccp(0.5, 0.5), noTouch=true})

        for k1, v1 in pairs(r_common) do
            local icon1 = G_addItem(cellBg, self.layerNum, ccp(iconBeginX1 + (k1-1)*(iconW+iconSpace) + iconW/2, iconY), iconW, v1, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3})
            if rGetFlag[1] == 2 then -- 已经领过
                local txtBg = G_addSp(cellBg, ccp(icon1:getPositionX(), icon1:getPositionY()), "ac_lhgf_txtBg5.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true, scale=iconW/100})
                local checkSp = G_addSp(txtBg, ccp(20, G_getH(txtBg)/2), "newUI_checkFlag_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
                G_addLb(txtBg,ccp(checkSp:getPositionX()+G_getW(checkSp)/2+2, checkSp:getPositionY()), getlocal("activity_hadReward"), G_getLS(18, 16),{anchorCcp=ccp(0, 0.5), fColor=G_ColorGreenNew})
            elseif rGetFlag[1] == 1 then -- 可领取
                G_addSp(icon1, getCenterPoint(icon1), "ac_lhgf_frame2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true})
            end
        end

        -- 特权奖励
        for k2, v2 in pairs(r_vip) do
            local icon2 = G_addItem(cellBg, self.layerNum, ccp(iconBeginX2 + (k2-1)*(iconW+iconSpace) + iconW/2, iconY), iconW, v2, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3})
            -- 光圈
            G_addSp(cellBg, ccp(icon2:getPositionX(), icon2:getPositionY()), "ac_lhgf_frame1.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=iconW/100})

            -- 当前等级奖励领取状态标识
            if self.vipFlag > 0 then
                if rGetFlag[2] == 2 then  -- 已经领过
                    local txtBg = G_addSp(cellBg, ccp(icon2:getPositionX(), icon2:getPositionY()), "ac_lhgf_txtBg5.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true, scale=iconW/100})
                    local checkSp = G_addSp(txtBg, ccp(20, G_getH(txtBg)/2), "newUI_checkFlag_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
                    G_addLb(txtBg,ccp(checkSp:getPositionX()+G_getW(checkSp)/2+2, checkSp:getPositionY()), getlocal("activity_hadReward"), G_getLS(18, 16),{anchorCcp=ccp(0, 0.5), fColor=G_ColorGreenNew})
                elseif rGetFlag[2] == 1 then -- 可领取
                    G_addSp(icon2, getCenterPoint(icon2), "ac_lhgf_frame2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true})
                end
            else
                local maskSp = G_addScale9Sp(cellBg, ccp(icon2:getPositionX(), icon2:getPositionY()), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=4, opacity=180})
                G_addSp(maskSp, getCenterPoint(maskSp), "newUI_lock2.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
            end

        end

        local function getLvReward(a, b, tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            local function getCallBack()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
            local method = nil
            if tag and tag == 1 then
                method = tag
            end
            acLhgfVoApi:getLvReward({mainLv}, method, getCallBack)
        end

        if r_common and SizeOfTable(r_common) > 0 then
            if rGetFlag[1] == 1 then
                -- 领奖
                local touchSp1 = G_addScale9Sp(cellBg, ccp(iconBeginX1, iconY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake((iconW+iconSpace)*SizeOfTable(r_common)-iconSpace, 100), {anchorCcp=ccp(0, 0.5), layerNum=self.layerNum, touchNum=5, callFun=getLvReward, opacity=0})
            end
        else
            G_addLb(cellBg,ccp(137, iconY), getlocal("alliance_info_content"), G_getLS(20, 18),{anchorCcp=ccp(0.5, 0.5), childNum=2})
        end

        if r_vip and SizeOfTable(r_vip) > 0 then
            if rGetFlag[2] == 1 and self.vipFlag > 0 then
                -- 领奖
                local touchSp2 = G_addScale9Sp(cellBg, ccp(iconBeginX2, iconY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake((iconW+iconSpace)*SizeOfTable(r_vip)-iconSpace, 100), {anchorCcp=ccp(0, 0.5), layerNum=self.layerNum, touchNum=5, callFun=getLvReward, tag=1, opacity=0})
            end
        else
            G_addLb(cellBg,ccp(390, iconY), getlocal("alliance_info_content"), G_getLS(20, 18),{anchorCcp=ccp(0.5, 0.5), childNum=2})
        end


        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end