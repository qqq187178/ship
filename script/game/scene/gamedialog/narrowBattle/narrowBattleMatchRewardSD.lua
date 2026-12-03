-- 狭路相逢 奖励领取界面
narrowBattleMatchRewardSD=newSmallDialog:new()

function narrowBattleMatchRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function narrowBattleMatchRewardSD:initOtherParams(params)
    
end

function narrowBattleMatchRewardSD:initContent()
    self.cellWidth = self.conW
    self.cellHeight = 152
    self.dataList = narrowBattleVoApi:checkMineSignUp() == true and narrowBattleVoApi:getMatchRewardList() or {}
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,95)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
		G_addWrapLb(self.bgLayer, ccp(self.conW/2, self.conH/2), getlocal("ac_sykt_myklqdjl"), G_t4, 350, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
	end

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.conH, 0}, 5}

    local oneKeyItem = nil
    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local canReward, rwdType = narrowBattleVoApi:checkCanReward()
        if canReward == true then

            local allReward = nil

            local function rwdCallBack(rewardTb)
                local tb = FormatItem(rewardTb,nil,true)
                if allReward == nil then
                    allReward = tb
                else
                    for k, v in pairs(tb) do
                        table.insert(allReward, v)
                    end
                end
                if allReward and #allReward > 0 then
                    FormatItem2(allReward,true,true,nil,self.bgLayer,nil,true)
                end
                if G_isNull(oneKeyItem) == false then
                    local canReward = narrowBattleVoApi:checkCanReward()
                    oneKeyItem:setEnabled(canReward)
                end
                self:refreshTv()
            end
            
            local function killRwdCallBack(rewardTb)
                allReward = FormatItem(rewardTb,nil,true)
                -- 再检查是否能领取排名奖励
                if rwdType[2] > 0 then
                    narrowBattleVoApi:requestReward(rwdCallBack,2,rwdType[2])
                else
                    rwdCallBack()
                end
            end

            if #rwdType[1] > 0 then
                narrowBattleVoApi:requestReward(killRwdCallBack,1,rwdType[1])
            else
                narrowBattleVoApi:requestReward(rwdCallBack,2,rwdType[2])
            end
        else
            G_showTipsDialog(getlocal("resourceWar_lb40"))
        end
    end
    oneKeyItem = G_addBtn(self.contentBg, self.layerNum, ccp(self.cellWidth/2, 45), getlocal("ac_lphm_lab4"), "newUI_btn6.png", "newUI_btn6.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6})
    local canReward = narrowBattleVoApi:checkCanReward()
    oneKeyItem:setEnabled(canReward)
end

function narrowBattleMatchRewardSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx + 1
        local cellData = self.dataList[index]

        local bkgSp = G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.cellWidth-10, self.cellHeight-6), {anchorCcp=ccp(0.5,0.5)} )
        local titleBgSp = G_addSp(bkgSp, ccp(0,G_getH(bkgSp)), "newUI_taskTitleBg.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

        local titleStr = ""
        if cellData.rwdType == 1 then
            titleStr = getlocal("narrowBattle_matchRewardTitle1",{cellData.id,cellData.realKill,cellData.killNum})
        elseif cellData.rwdType == 2 then
            local starStr = cellData.addStar >= 0 and "+"..cellData.addStar or cellData.addStar
            titleStr = getlocal("narrowBattle_matchRewardTitle2",{cellData.rank,starStr})
        end
        G_addWrapLb(titleBgSp, ccp(20,G_getH(titleBgSp)/2), titleStr, G_getLS(20,16), G_getW(bkgSp)-40, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        local posXTb = G_getIconSequencePosx(1,90,15,4)
        local posY = 55
        for k, v in pairs(cellData.reward) do
            local itemIconSp,itemIconScale = G_addItem(bkgSp, self.layerNum, ccp(posXTb[k],posY), 80, v, {callFun=checkTvScroll,anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
        end

        local function clickHandler()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if cellData.canReward == true then
                    local function rwdCallBack(rewardTb)
                        if rewardTb then
                            FormatItem2(rewardTb,true,true)
                        end
                        self:refreshTv()
                    end
                    if cellData.rwdType == 1 then
                        narrowBattleVoApi:requestReward(rwdCallBack,cellData.rwdType,{cellData.id})
                    elseif cellData.rwdType == 2 then
                        narrowBattleVoApi:requestReward(rwdCallBack,cellData.rwdType,cellData.rank)
                    end
                end
            end
        end
        local btnStr = cellData.canReward == true and getlocal("daily_scene_get") or getlocal("activity_hadReward")
        local btnItem = G_addBtn(bkgSp, self.layerNum, ccp(self.cellWidth-20, posY), btnStr, "newUI_btn6.png", "newUI_btn6.png", clickHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=3, scale=0.85, fsize=G_getLS(20,16)/0.85})
        btnItem:setEnabled(cellData.canReward)

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function narrowBattleMatchRewardSD:refreshTv()
    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    G_showLoginLoading()
    self.dataList = narrowBattleVoApi:getMatchRewardList()
    self.tvNum = SizeOfTable(self.dataList)
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    G_cancleLoginLoading()
end


