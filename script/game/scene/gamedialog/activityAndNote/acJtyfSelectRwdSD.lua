
-- 军团研发 选择杰出奖励
acJtyfSelectRwdSD=newSmallDialog:new()

function acJtyfSelectRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acHymz/acHymzImage1")
    return nc
end

function acJtyfSelectRwdSD:dispose()
    G_rp("public/acHymz/acHymzImage1")
end

function acJtyfSelectRwdSD:initOtherParams(params)
    if params and params.selectIdx then
        self.selectIdx = params.selectIdx
    end
end

function acJtyfSelectRwdSD:initContent()
    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    self:initLayer(self.bgLayer)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.dialogHeight-200, 110}, 5}
end

function acJtyfSelectRwdSD:initLayer(layer)

    local targetBgSp = G_addSp(layer, ccp(self.dialogWidth/2, self.dialogHeight-125), "acHymz_selectBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local rwdTb = acJtyfVoApi:getGoodRewardList()

    local function refreshTargetRwd()
        if self.selectIdx == nil or self.selectIdx == 0 then
            do return end
        end
        local cellData = rwdTb[self.selectIdx]
        if cellData then

            local selectBgSp = tolua.cast(targetBgSp:getChildByTag(101), "CCSprite")
            if selectBgSp then
                selectBgSp:removeFromParentAndCleanup(true)
            end

            local selectAddSp = tolua.cast(targetBgSp:getChildByTag(100), "CCSprite")
            if selectAddSp then
                selectAddSp:removeFromParentAndCleanup(true)
            end

            local nodeTmp = tolua.cast(targetBgSp:getChildByTag(102), "CCNode")
            if nodeTmp then
                nodeTmp:removeFromParentAndCleanup(true)
            end

            local itemNode = CCNode:create()
            itemNode:setPosition(G_getW(targetBgSp)/2, G_getH(targetBgSp)/2)
            itemNode:setTag(102)
            targetBgSp:addChild(itemNode)

            local rwdItem = FormatItem(cellData.r, nil, true)[1]
            G_addItem(itemNode, self.layerNum, ccp(0,0), 80, rwdItem, {anchorCcp=ccp(0.5,0.5),touchNum=6, isShowNum=true, childNum=1})

            local nameLb = tolua.cast(targetBgSp:getChildByTag(103), "CCLabelTTF")
            if nameLb == nil then
                G_addWrapLb(targetBgSp, ccp(G_getW(targetBgSp)/2,-2), rwdItem.name, G_getLS(20,16), 400, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", isBold=true, fColor=G_newColorBlue1, tag=103})
            else
                nameLb:setString(rwdItem.name)
            end
        end
    end

    if self.selectIdx == nil or self.selectIdx == 0 then
        G_addSp(targetBgSp, ccp(G_getW(targetBgSp)/2, G_getH(targetBgSp)/2), "acHymz_selectBg2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=101})
        G_addSp(targetBgSp, ccp(G_getW(targetBgSp)/2, G_getH(targetBgSp)/2), "newUI_plusBtn3.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=100, scale=0.8})
    else
        refreshTargetRwd()
    end

    local tvBgSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 95), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-20, G_getPy(targetBgSp)-G_getH(targetBgSp)/2-40-5-95), {anchorCcp=ccp(0.5, 0)})

    local dataList = rwdTb
    local rowNum = 5
    local tvNum = math.ceil(SizeOfTable(dataList)/rowNum)
    local listTv = nil
    local cellWidth = G_getW(tvBgSp)
    local cellHeight = 120
    local posXTb = G_getIconSequencePosx(2,100,cellWidth/2,rowNum)
    local borderSpTb = {}

    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local function clickHandler(p1,p2,tag)
                if checkTvScroll() == false then
                    do return end
                end
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local cellIdx = tag - 100
                if self.selectIdx ~= cellIdx then
                    local oldBorderSp = borderSpTb[self.selectIdx]
                    if G_isNull(oldBorderSp) == false then
                        oldBorderSp:setVisible(false)
                    end
                    self.selectIdx = cellIdx
                    local newBorderSp = borderSpTb[self.selectIdx]
                    if G_isNull(newBorderSp) == false then
                        newBorderSp:setVisible(true)
                    end
                    refreshTargetRwd()
                end
            end

            for i = 1, rowNum, 1 do
                local cellIdx = idx*rowNum + i
                local cellData = dataList[cellIdx]
                if cellData then

                    local propItem = FormatItem(cellData.r, nil, true)[1]

                    local iconSp = G_addItem(cell, self.layerNum, ccp(posXTb[i], cellHeight - 45), 80, propItem, {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=true, childNum=1, callFun=checkTvScroll})

                    local borderSp = G_addSp(cell, ccp(G_getPx(iconSp), G_getPy(iconSp)), "newUI_select3.png", {layerNum=self.layerNum, touchNum=4, anchorCcp=ccp(0.5,0.5), childNum=1, callFun=clickHandler, tag=100+cellIdx})
                    borderSpTb[cellIdx] = borderSp
                    borderSp:setVisible(self.selectIdx == cellIdx)

                    if cellData.limit then
                        local leftNum = cellData.limit - acJtyfVoApi:getGoodPropBuyTimes(cellData.i)
                        G_addWrapLb(cell, ccp(G_getPx(iconSp), cellHeight - 90), getlocal("ac_redbagback_lb3",{leftNum,cellData.limit}), G_getLS(20,16), 90, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
                    end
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,G_getH(tvBgSp)-20),nil)
    listTv:setPosition(0,10)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setMaxDisToBottomOrTop(50)
    tvBgSp:addChild(listTv)

    local function btnHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acJtyfVoApi:setGoodSelectIdx(self.selectIdx)
        self:closeNew()
    end

    -- 1次
    local btnItem1, btnMenu, btnLb1 = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("dailyAnswer_tab1_btn"), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16)})
    btnItem1:setPosition(self.dialogWidth/2, 55)
end
