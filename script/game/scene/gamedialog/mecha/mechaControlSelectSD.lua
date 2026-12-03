
-- 灭世机甲 控制室选择碎片小界面
mechaControlSelectSD=newSmallDialog:new()

function mechaControlSelectSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    return nc
end

function mechaControlSelectSD:dispose()

end

function mechaControlSelectSD:initOtherParams(params)
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
    if params.selectTb then
        self.initSelectTb = params.selectTb
    end
    if params.deviceIdx then
        self.deviceIdx = params.deviceIdx
    end
end

function mechaControlSelectSD:initContent()

    local selectList = {}
    local numLbTb = {}
    self.expPropList = mechaVoApi:getMechaControlExpPropList()
    for k,v in pairs(self.expPropList) do
        if self.initSelectTb then
            local initNum = self.initSelectTb[v.key]
            if initNum and initNum > 0 then
                selectList[k] = initNum
            end
        end
    end

    local tvBgSp = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(self.conW, self.conH-100), {anchorCcp=ccp(0.5,1), childNum=0})

    local function getSelectList()
        local clist = {}
        for k,v in pairs(selectList) do
            local idx = tonumber(k)
            if self.expPropList[idx] and self.expPropList[idx].key and v > 0 then
                clist[self.expPropList[idx].key] = v
            end
        end
        return clist
    end

    -- 当前所选道具的经验值总和
    function getSelectExp()
        local tmp = getSelectList()
        local exp = 0
        for k,v in pairs(tmp) do
            exp = exp + (mechaVoApi:getControlPropExp(k) * v)
        end
        return exp
    end

    local totalNumLb = G_addLb(self.contentBg, ccp(self.conW/2,80), getlocal("mecha_control_getExp",{getSelectExp()}), 20, {anchorCcp=ccp(0.5,0.5)})

    -- 检测经验道具是否够升到上限等级
    local function checkUpLimit()
        local tmp = getSelectList()
        local nextLv = mechaVoApi:computeControlNextLv(self.deviceIdx, tmp) or 0
        local limitLv = mechaVoApi:getDeviceLimitLv(self.deviceIdx)
        if nextLv >= limitLv then
            return true
        end
        return false
    end

    local function refreshNumHandler(index, num)
        if self.expPropList[index] then
            if selectList[index] == nil then
                selectList[index] = 0
            end
            if num == 0 then
                selectList[index] = num
            else
                if num > 0 then
                    if checkUpLimit() == true then
                        G_showTipsDialog(getlocal("mecha_control_prompt4"))
                        do return end
                    end
                end
                if num < 0 and selectList[index] < 1 then
                    do return end
                elseif num > 0 and selectList[index] >= self.expPropList[index].num then
                    do return end
                end
                selectList[index] = selectList[index] + num
                if G_isNull(totalNumLb) == false then
                    totalNumLb:setString(getlocal("mecha_control_getExp",{getSelectExp()}))
                end
            end
            if numLbTb[index] and G_isNull(numLbTb[index]) == false then
                numLbTb[index]:setString(selectList[index])
            end
        end
    end

    local allCheckSp = nil
    local function clickAllHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if G_isNull(allCheckSp) == false then
            local flag = allCheckSp:isVisible()
            if flag == false then
                for k,v in pairs(self.expPropList) do
                    refreshNumHandler(k, 0)
                end
            end
            local needExp = mechaVoApi:getDeviceExpToLimitLv(self.deviceIdx)
            for k,v in pairs(self.expPropList) do
                local propExp = mechaVoApi:getControlPropExp(v.key)
                local needNum = math.ceil(needExp / propExp)
                if needNum > v.num then
                    needExp = needExp - (propExp * v.num)
                    refreshNumHandler(k, flag == true and 0 or v.num)
                else
                    refreshNumHandler(k, flag == true and 0 or needNum)
                    do break end
                end
            end
            allCheckSp:setVisible(not flag)
            if G_isNull(totalNumLb) == false then
                totalNumLb:setString(getlocal("mecha_control_getExp",{getSelectExp()}))
            end
        end
    end
    local checkBgSp = G_addSp(self.contentBg, ccp(self.conW-120, 40), "newUI_select2.png", {noTouch=true,anchorCcp=ccp(0.5,0.5), childNum=2})
    allCheckSp = G_addSp(self.contentBg, ccp(G_getPx(checkBgSp), G_getPy(checkBgSp)), "newUI_select1.png", {callFun=clickAllHandler, layerNum=self.layerNum, touchNum=6, anchorCcp=ccp(0.5,0.5), childNum=3})
    allCheckSp:setVisible(false)

    G_addWrapLb(self.contentBg, ccp(G_getPx(allCheckSp)+G_getW(allCheckSp)/2+3,G_getPy(allCheckSp)), getlocal("mecha_control_autoSelect"), G_getLS(20,16), self.conW-(G_getPx(allCheckSp)+G_getW(allCheckSp)/2)-10, {anchorCcp=ccp(0,0.5), childNum=3, lbType="center", lbTypeV="center", isBold=true})

    local tvWidth = self.conW-12
    local cellHeight = 135
    local iconHeight = 80
    local oneRowNum = 4
    local cellNum = math.ceil(SizeOfTable(self.expPropList)/oneRowNum)
    local listTv = nil
    local posXTb = G_getIconSequencePosx(2,tvWidth/oneRowNum,tvWidth/2,oneRowNum)
    
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for k = 1, oneRowNum, 1 do
                local index = idx*oneRowNum + k
                local cellData = self.expPropList[index]
                if cellData then

                    local function checkTvScroll()
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            return true
                        else
                            return false
                        end
                    end

                    local iconSp = G_addItem(cell, self.layerNum, ccp(posXTb[k],cellHeight-5-iconHeight/2), iconHeight, cellData, {callFun=checkTvScroll,touchNum=3,isShowNum=true,anchorCcp=ccp(0.5,0.5)})
                    
                    local numBg = G_addSp(cell, ccp(G_getPx(iconSp),G_getPy(iconSp)-iconHeight/2-10), "newUI_numBkg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
                    local numLb = G_addWrapLb(numBg, ccp(G_getW(numBg)/2,G_getH(numBg)/2), selectList[index] or 0, 18, 50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                    numLbTb[index] = numLb

                    local function clickSub()
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if checkTvScroll() == false then
                            do return end
                        end
                        PlayEffect(audioCfg.mouseClick)
                        refreshNumHandler(index, -1)
                    end
                    local function clickAdd()
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if checkTvScroll() == false then
                            do return end
                        end
                        PlayEffect(audioCfg.mouseClick)
                        refreshNumHandler(index, 1)
                    end
                    local subBtnSp = G_addSp(numBg, ccp(10, G_getH(numBg)/2), "newUI_minBtn.png", {callFun=clickSub,layerNum=self.layerNum, touchNum=3,anchorCcp=ccp(0.5,0.5), childNum=1})
                    local addBtnSp = G_addSp(numBg, ccp(G_getW(numBg)-10, G_getH(numBg)/2), "newUI_plusBtn.png", {callFun=clickAdd,layerNum=self.layerNum, touchNum=3,anchorCcp=ccp(0.5,0.5), childNum=1})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,G_getH(tvBgSp)-10),nil)
    listTv:setPosition(6,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    tvBgSp:addChild(listTv,3)

    if cellNum < 1 then
        G_addWrapLb(tvBgSp, ccp(G_getW(tvBgSp)/2,G_getH(tvBgSp)/2), getlocal("mecha_control_prompt3"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end 

    -- G_addScale9Sp(self.contentBg, ccp(6,120), "newUI_bkg9.png", CCRect(9, 9, 2, 2), CCSizeMake(tvWidth, self.conH-130), {anchorCcp=ccp(0,0), childNum=2,})

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg)-5, G_getPy(self.contentBg)-G_getH(self.contentBg)+125}, 5}

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tmp = getSelectList()
        if SizeOfTable(tmp) < 1 then
            G_showTipsDialog(getlocal("mecha_control_prompt2"))
            do return end
        end
        local cb = self.operateCallBack
        self:close()
        cb(tmp)
    end
    local okItem , btnMenu = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), getlocal("confirm"), "newUI_btn4.png","newUI_btn4.png", clickHandler, {touchNum=6, anchorCcp=ccp(0.5,0.5)})
    okItem:setPosition(self.conW*0.5, 40)
end








