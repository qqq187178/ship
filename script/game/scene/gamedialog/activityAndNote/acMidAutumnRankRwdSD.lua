-- 月圆祈福 排行榜奖励预览
acMidAutumnRankRwdSD=newSmallDialog:new()

function acMidAutumnRankRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acFyjh/acFyjhImage1")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function acMidAutumnRankRwdSD:dispose()
    G_rp("public/acFyjh/acFyjhImage1")
    G_rp("public/seaDrillWar/seaDrillWar")
end

function acMidAutumnRankRwdSD:initOtherParams(params)
end

function acMidAutumnRankRwdSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acMidAutumnRankRwdSD:initLayer(layer)

    local dataList = acMidAutumnVoApi:getRankReward()
    local cellNum = #dataList
    local cellHeight = 105
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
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

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "acFyjh_rwdBg.png", CCRect(29, 29, 2, 2), CCSizeMake(self.conW-16,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                G_addSp(bgSp, ccp(100,G_getH(bgSp)/2), "acFyjh_rwdLine.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})

                local mapStr = nil
                if cellData[1][1] == cellData[1][2] then
                    mapStr = getlocal("ac_zlcb_pmjl1",{cellData[1][1]})
                else
                    mapStr = getlocal("ac_zlcb_pmjl2",{cellData[1][1],cellData[1][2]})
                end
                G_addWrapLb(bgSp, ccp(50,G_getH(bgSp)/2), mapStr, G_getLS(20,16), 95, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                local rwdTb = FormatItem(cellData[2], nil, true)
                local rwdNum = #rwdTb
                local posXTb = G_getIconSequencePosx(1, 70, 115, 6)
                for k, v in pairs(rwdTb) do
                    local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(k-1)%6+1],G_getH(bgSp)/2), 60, v, {callFun=checkTvScroll,anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true,showFdj=true})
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-5-130),nil)
    listTv:setPosition(0,130)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    local bottomBg = G_addSp(layer, ccp(self.conW/2,15), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
    bottomBg:setScale(524/bottomBg:getContentSize().width)

    local myScoreLb = G_addWrapLb(bottomBg, ccp(25, G_getH(bottomBg)/2+5), getlocal("ac_fshh_title",{acMidAutumnVoApi:getBlessPoint()}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
    myScoreLb:setScale(1/bottomBg:getScale())

    local canReward,status,rank=acMidAutumnVoApi:canRankReward()
    local myRankStr = getlocal("dimensionalWar_out_of_rank")
    if rank ~= nil then
        myRankStr = rank
    end
    local myRankLb = G_addWrapLb(bottomBg, ccp(25, G_getH(bottomBg)/2-5), getlocal("ac_smpm_lb2",{myRankStr}), G_getLS(20,16), 300, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
    myRankLb:setScale(1/bottomBg:getScale())

    local btnItem1
    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local canReward1,status1,rank1=acMidAutumnVoApi:canRankReward()
        if canReward1==true then
            local function callback()
                if G_isNull(btnItem1) == false then
                    btnItem1:setEnabled(false)
                    local btnLb = tolua.cast(btnItem1:getChildByTag(37),"CCLabelTTF")
                    if btnLb then
                        btnLb:setString(getlocal("activity_hadReward"))
                    end
                end
            end
            acMidAutumnVoApi:midAutumnRequest(6,rank1,callback)
        end
    end
    local btnStr = getlocal("daily_scene_get")
    local btnFlag = false
    if rank ~= nil then
        if canReward == true then
            btnFlag = true
        else
            if status == 2 then
                btnStr = getlocal("activity_hadReward")
            end
        end
    end
    btnItem1 = G_addBtn(bottomBg, self.layerNum, ccp(0, 0), btnStr, "newUI_btn4.png","newUI_btn4.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3, lbTag=37})
    btnItem1:setAnchorPoint(ccp(1,0.5))
    btnItem1:setPosition(G_getW(bottomBg)-15, G_getH(bottomBg)/2)
    btnItem1:setEnabled(btnFlag)
end


