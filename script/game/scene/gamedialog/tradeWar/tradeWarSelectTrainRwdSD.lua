
-- 贸易战 选择军团护航任务的奖励道具 小界面
tradeWarSelectTrainRwdSD=newSmallDialog:new()

function tradeWarSelectTrainRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function tradeWarSelectTrainRwdSD:dispose()
end

function tradeWarSelectTrainRwdSD:initOtherParams(params)
    if params and params.boxIdx then
        self.boxIdx = params.boxIdx
    end
    if params and params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function tradeWarSelectTrainRwdSD:initContent()
    
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function tradeWarSelectTrainRwdSD:initLayer(layer)
    local cellWidth = self.conW-20
    local cellHeight = 140
    local selectNumMax = tradeWarVoApi:getCfg("farward")
    local selectTb = tradeWarVoApi:getTrainBoxSelectRwdIdx(self.boxIdx) or {}
    local boxRwdTb = tradeWarVoApi:getTrainBoxRewardList(self.boxIdx)
    local oneRowNum = 5
    local cellNum = math.ceil(#boxRwdTb/oneRowNum)
    local listTv = nil
    local posXTb = G_getIconSequencePosx(2,cellWidth/oneRowNum,cellWidth/2,oneRowNum)
    
    local function checkSelect(idx)
        for k, v in pairs(selectTb) do
            if v == idx then
                return true
            end
        end
        return false
    end

    local function markSelect(idx, flag)
        local findIdx = nil
        for k, v in pairs(selectTb) do
            if v == idx then
                findIdx = k
                break
            end
        end
        if flag == true then
            if findIdx == nil then
                table.insert(selectTb, idx)
            end
        else
            if findIdx then
                table.remove(selectTb, findIdx)
            end
        end
    end

    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function clickHandler(p1, p2, tag)
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function setCheckFunc(id, flag)
                        if G_isNull(cell) == false then
                            local checkBgSp = tolua.cast(cell:getChildByTag(1000 + id), "CCSprite")
                            if checkBgSp then
                                local pic = flag == true and 2 or 1
                                markSelect(id, flag)
                                G_changeSprite(checkBgSp, "newUI_check_"..pic..".png")
                            end
                        end
                    end
                    local cellIdx = tag - 100
                    local flag = checkSelect(cellIdx)
                    if flag == false and #selectTb >= selectNumMax then
                        G_showTipsDialog(getlocal("tradeWar_aTradePrompt8",{selectNumMax}))
                        do return end
                    end
                    setCheckFunc(cellIdx, flag ~= true)
                end
            end

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            
            for rowIdx = 1, oneRowNum, 1 do
                local cellIdx = idx*oneRowNum + rowIdx
                local propItem = boxRwdTb[cellIdx]
                if propItem then
                    local itemSp = G_addItem(cell, self.layerNum, ccp(posXTb[rowIdx],cellHeight/2+10), 80, propItem, {callFun=checkTvScroll,anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true,childNum=2,showFdj=true})
                    
                    if tradeWarVoApi:checkIsNewReward(propItem) == true then
                        G_addSp(itemSp, ccp(0, G_getH(itemSp)), "newUI_icon_new.png", {noTouch=true, anchorCcp=ccp(0.25, 0.75), childNum=10, scale=0.8})
                    end

                    local isCheck = checkSelect(cellIdx)
                    local checkBgSp = G_addSp(cell, ccp(G_getPx(itemSp),G_getPy(itemSp)-40-30), "newUI_check_"..(isCheck and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3, tag=1000+cellIdx})

                    local touchSp = G_addSp(checkBgSp, getCenterPoint(checkBgSp), "newUI_check_1.png", {layerNum=self.layerNum, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=2, tag=100+cellIdx})
                    touchSp:setVisible(false)
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW-20,self.conH-100),nil)
    listTv:setPosition(10,95)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv,2)

    G_addScale9Sp(layer, ccp(10,90), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-20,self.conH-90), {anchorCcp=ccp(0,0), childNum=1})

    local function changeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function sortFun(a,b)
			if a and b then
				return a < b
			end
		end
		table.sort(selectTb, sortFun)
        if #selectTb < selectNumMax then
            G_showTipsDialog(getlocal("tradeWar_aTradePrompt9",{selectNumMax}))
            do return end
        end
        local function changeCallBack()
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            if self.operateCallBack then
                self.operateCallBack()
            end
            self:close()
        end
        tradeWarVoApi:requestSelectBoxReward(changeCallBack,self.boxIdx,selectTb)
    end
    local changeItem = G_addBtn(layer, self.layerNum, ccp(0,0), getlocal("confirm"), "newUI_btn5.png","newUI_btn5.png", changeHandler, {fsize=G_getLS(20,16), textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    changeItem:setPosition(self.conW/2, 45)
end


