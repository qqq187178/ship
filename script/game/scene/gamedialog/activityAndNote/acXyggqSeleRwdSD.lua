
acXyggqSeleRwdSD=newSmallDialog:new()

function acXyggqSeleRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acHymz/acHymzImage1")
    return nc
end

function acXyggqSeleRwdSD:dispose()
    G_rp("public/acHymz/acHymzImage1")
end

function acXyggqSeleRwdSD:initOtherParams(params)
    if params.rwdIdx then
        self.rwdIdx = params.rwdIdx
    end
end

function acXyggqSeleRwdSD:initContent()
    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    self:initLayer(self.bgLayer)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.dialogHeight-200, 110}, 5}
end

function acXyggqSeleRwdSD:initLayer(layer)

    local targetBgSp = G_addSp(layer, ccp(self.dialogWidth/2, self.dialogHeight-115), "acHymz_selectBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local rwdTb = acXyggqVoApi:getSelectRewardList()

    local selectIdx = acXyggqVoApi:getGiftSelectRwdIdx()
    if rwdTb[selectIdx] == nil then
        selectIdx = 0
    end
    local function refreshTargetRwd()
        if selectIdx == nil or selectIdx == 0 then
            do return end
        end
        local rwdItem = rwdTb[selectIdx]
        if rwdItem then

            local selectBgSp = tolua.cast(targetBgSp:getChildByTag(101), "CCSprite")
            if selectBgSp then
                selectBgSp:removeFromParentAndCleanup(true)
            end

            local nodeTmp = tolua.cast(targetBgSp:getChildByTag(102), "CCNode")
            if nodeTmp then
                nodeTmp:removeFromParentAndCleanup(true)
            end

            local itemNode = CCNode:create()
            itemNode:setPosition(G_getW(targetBgSp)/2, G_getH(targetBgSp)/2)
            itemNode:setTag(102)
            targetBgSp:addChild(itemNode)

            G_addItem(itemNode, self.layerNum, ccp(0,0), 80, rwdItem, {anchorCcp=ccp(0.5,0.5),touchNum=6, isShowNum=true, childNum=1, tag=102})

            local nameLb = tolua.cast(targetBgSp:getChildByTag(103), "CCLabelTTF")
            if nameLb == nil then
                G_addWrapLb(targetBgSp, ccp(G_getW(targetBgSp)/2,-2), rwdItem.name, G_getLS(20,16), 400, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", isBold=true, fColor=G_newColorBlue1, tag=103})
            else
                nameLb:setString(rwdItem.name)
            end
        end
    end

    if selectIdx == nil or selectIdx == 0 then
        local selectBgSp = G_addTouchSprite(targetBgSp, ccp(G_getW(targetBgSp)/2, G_getH(targetBgSp)/2), "acHymz_selectBg2.png", {tag=101, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        G_addSp(selectBgSp, ccp(G_getW(selectBgSp)/2, G_getH(selectBgSp)/2), "newUI_plusBtn3.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})
    else
        refreshTargetRwd()
    end

    local tvBgSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 95), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-30, 230), {anchorCcp=ccp(0.5, 0)})

    local dataList = rwdTb
    local rowNum = 5
    local tvNum = math.ceil(SizeOfTable(dataList)/rowNum)
    local listTv = nil
    local cellWidth = G_getW(tvBgSp)
    local cellHeight = 150
    local posXTb = G_getIconSequencePosx(2,100,cellWidth/2,rowNum)
    local checkSpTb = {}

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
                if selectIdx ~= cellIdx then
                    local oldCheckSp = checkSpTb[selectIdx]
                    if oldCheckSp and G_isNull(oldCheckSp) == false then
                        G_changeSprite(oldCheckSp, "newUI_check_1.png")
                    end
                    selectIdx = cellIdx
                    local newCheckSp = checkSpTb[selectIdx]
                    if newCheckSp and G_isNull(newCheckSp) == false then
                        G_changeSprite(newCheckSp, "newUI_check_2.png")
                    end
                    refreshTargetRwd()
                end
            end

            for i = 1, rowNum, 1 do
                local cellIdx = idx*rowNum + i
                local cellData = dataList[cellIdx]
                if cellData then
                    local iconSp = G_addItem(cell, self.layerNum, ccp(posXTb[i], cellHeight - 50), 80, cellData, {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=true, childNum=1, callFun=checkTvScroll})

                    local checkPic = selectIdx == cellIdx and "newUI_check_2.png" or "newUI_check_1.png"
                    local checkSp = G_addTouchSprite(cell, ccp(posXTb[i], 25), checkPic, {tag=100+cellIdx, layerNum=self.layerNum, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
                    checkSpTb[cellIdx] = checkSp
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
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    tvBgSp:addChild(listTv)

    local function btnHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if selectIdx == nil or selectIdx == 0 or rwdTb[selectIdx] == nil then
            G_showTipsDialog(getlocal("acHymz_lotteryTip1"))
            do return end
        end

        local function rCallBack()
            if self.parent and self.parent.refreshTopNode then
                self.parent:refreshTopNode()
            elseif self.parent and self.parent.initTop then
                self.parent:initTop()
            end
            self:close()
        end
        acXyggqVoApi:requestSelectRwd(rCallBack,selectIdx)
    end

    -- 1次
    local btnItem1, btnMenu, btnLb1 = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("dailyAnswer_tab1_btn"), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16)})
    btnItem1:setPosition(self.dialogWidth/2, 50)
end
