
-- 活动 海钓时光 钓鱼结算小面板
acHdsgResultSD=newSmallDialog:new()

function acHdsgResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showType = 1 -- 1:图鉴 2：关卡获得

    G_ap("public/acHdsg/acHdsgFishIconImage1")
    G_ap("public/acHdsg/acHdsgGameImage1")
    return nc
end

function acHdsgResultSD:initOtherParams(params)
    if params and params.cb then
        self.cb = params.cb
    end
end

function acHdsgResultSD:disposeOther()
    G_rp("public/acHdsg/acHdsgFishIconImage1")
    G_rp("public/acHdsg/acHdsgGameImage1")
end

function acHdsgResultSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    self.verStr = ""
    local acVo = acHdsgVoApi:getAcVo()
    if acVo and acVo.version > 1 then
        self.verStr = "_v"..acVo.version
    end
    
    self.bgLayer:setOpacity(150)

    local titleBgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-300), "acHdsg_game_resultBg"..self.verStr..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)-137), getlocal("ac_hdsg_resultTitle"), G_getLS(24,20), 225, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

    local deepBgSp = G_addSp(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)-160), "acHdsg_game_resultTitleBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(deepBgSp, ccp(G_getW(deepBgSp)/2, G_getH(deepBgSp)/2), getlocal("ac_hdsg_resultDeep",{acHdsgVoApi:getCurDeep()}), G_getLS(28,24), 350, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=ccc3(183,247,255)})

    local posY = G_getPy(deepBgSp) - G_getH(deepBgSp) - 5
    if acHdsgVoApi:getTempData("new") == 1 then
        local newBgSp = G_addSp(titleBgSp, ccp(G_getW(titleBgSp)/2, posY), "acHdsg_game_resultNewBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

        G_addWrapLb(newBgSp, ccp(G_getW(newBgSp)/2, G_getH(newBgSp)/2), getlocal("ac_hdsg_resultNew"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=ccc3(133,167,219)})

        posY = posY - G_getH(newBgSp) - 5
    end

    local buffType, buffValue = acHdsgVoApi:getBuffTypeAndValue()
    if buffType and buffValue then
        local buffBgSp = G_addSp(titleBgSp, ccp(G_getW(titleBgSp)/2, posY), "acHdsg_game_resultBuffBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

        local propCfg = {hdsg={{[acHdsgVoApi:getCfg("bpProp")[buffType]]=1,index=1}}}
        local buffItem = FormatItem(propCfg, nil, true)[1]

        G_addItem(buffBgSp, self.layerNum, ccp(G_getW(buffBgSp)/2, G_getH(buffBgSp)/2), 40, buffItem, {anchorCcp=ccp(1,0.5),touchNum=5,childNum=1,isShowNum=false,isNoBg=true,isHideInfoPanelNum=true})

        G_addLb(buffBgSp, ccp(G_getW(buffBgSp)/2, G_getH(buffBgSp)/2), "+"..(buffValue*100).."%", 22, {anchorCcp=ccp(0,0.5),childNum=1,fColor=G_ColorEquipGreen})

        posY = posY - G_getH(buffBgSp) - 5
    end
    
    local cellWidth = self.dialogWidth
    local cellHeight = 245
    local dataList = acHdsgVoApi:getResultFishList()
    local rowNum = 3
    local posXTb = G_getIconSequencePosx(2,160,cellWidth/2,rowNum)
    local cellNum = math.ceil(SizeOfTable(dataList)/rowNum)
    local tvHeight = cellNum > 1 and 400 or cellHeight

    local rwdTv = nil
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            for i = 1, rowNum, 1 do
                local cellIdx = idx*rowNum + i
                local cellData = dataList[cellIdx]
                if cellData then

                    local fishKey = cellData[1]
                    local fishNum = cellData[2]
                    local fishCfg = acHdsgVoApi:getFishCfg(fishKey)

                    local function clickHandler()
                        if rwdTv and rwdTv:getScrollEnable()==true and rwdTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            local function rwdCallBack()
                                
                            end
                            acHdsgVoApi:showBookDetailSD(self.layerNum+1, self, fishKey, 2, rwdCallBack)
                        end
                    end

                    local bgSp = G_addSp(cell, ccp(posXTb[i], cellHeight-15), "acHdsg_game_resultCellBg.png", {layerNum=self.layerNum, touchNum=3, callFun=clickHandler, anchorCcp=ccp(0.5, 1), childNum=1})

                    G_addSp(bgSp, ccp((G_getW(bgSp)-3)/2, G_getH(bgSp)-75), acHdsgVoApi:getFishPhotoStr(fishKey, true), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})

                    -- 星级
                    if fishCfg.s then
                        local starPosXTb = G_getIconSequencePosx(1,23,10,fishCfg.s)
                        for i = 1, fishCfg.s, 1 do
                            G_addSp(bgSp, ccp(starPosXTb[i], G_getH(bgSp)-13), "acHdsg_star.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1, scale=0.4})
                        end
                    end

                    G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, 50), acHdsgVoApi:getFishNameStr(fishKey), G_getLS(20,16), G_getW(bgSp)-10, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=3})

                    local numBgSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2, -5), "acHdsg_game_resultNumBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

                    G_addBMLb(numBgSp, ccp(G_getW(numBgSp)/2, G_getH(numBgSp)/2), string.format("X%d", fishNum), "public/acHdsg/ac_hdsg_font.fnt", 20, {anchorCcp = Anchor.MiddleCenter, zorder = 1})

                    if fishCfg.r1 then
                        local item = FormatItem(fishCfg.r1, nil, true)[1]

                        G_addItem(bgSp, self.layerNum, ccp(G_getW(bgSp)/2, 15), 40, item, {anchorCcp=ccp(1,0.5),touchNum=3,childNum=1,isShowNum=false,isNoBg=true})

                        G_addLb(bgSp, ccp(G_getW(bgSp)/2+2, 15), item.num, 22, {anchorCcp=ccp(0,0.5),childNum=1})
                    end

                    if acHdsgVoApi:checkFishIsFirst(fishKey) then
                        local newSp = G_addSp(bgSp, ccp(12, G_getH(bgSp)), "newUI_icon_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})
                        newSp:setRotation(-20)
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
    rwdTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvHeight),nil)
    rwdTv:setPosition(0,posY - tvHeight)
    rwdTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    rwdTv:setMaxDisToBottomOrTop(50)
    titleBgSp:addChild(rwdTv)

    local forbidTouchSp1 = G_addScale9Sp(titleBgSp, ccp(self.dialogWidth/2, posY), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), childNum=1, layerNum=self.layerNum, touchNum=5})
    forbidTouchSp1:setVisible(false)

    local forbidTouchSp2 = G_addScale9Sp(titleBgSp, ccp(self.dialogWidth/2, posY-tvHeight), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=1, layerNum=self.layerNum, touchNum=5})
    forbidTouchSp2:setVisible(false)

    local resBgSp1 = G_addSp(titleBgSp, ccp(G_getW(titleBgSp)/2-120, posY - tvHeight - G_is5x(50,30)), "acHdsg_game_resultResBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local propItem1 = acHdsgVoApi:getPropItemByCfgKey("dcp")

    local coinNum, scoreNum = acHdsgVoApi:getResultCoinAndScore()

    G_addItem(resBgSp1, self.layerNum, ccp(25, G_getH(resBgSp1)/2), 40, propItem1, {anchorCcp=ccp(0.5,0.5),touchNum=5,childNum=1,isShowNum=false,isNoBg=true})

    G_addLb(resBgSp1, ccp(55, G_getH(resBgSp1)/2), coinNum, 22, {anchorCcp=ccp(0,0.5),childNum=1})

    local resBgSp2 = G_addSp(titleBgSp, ccp(G_getW(titleBgSp)/2+130, G_getPy(resBgSp1)), "acHdsg_game_resultResBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local propItem2 = acHdsgVoApi:getPropItemByCfgKey("sProp")

    G_addItem(resBgSp2, self.layerNum, ccp(25, G_getH(resBgSp2)/2), 40, propItem2, {anchorCcp=ccp(0.5,0.5),touchNum=5,childNum=1,isShowNum=false,isNoBg=true})

    G_addLb(resBgSp2, ccp(55, G_getH(resBgSp2)/2), scoreNum, 22, {anchorCcp=ccp(0,0.5),childNum=1})

    local addPropItem = acHdsgVoApi:getPropItemByCfgKey("mcp")

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function rCallBack()
            if self.cb then
                self.cb()
            end
            self:close()
        end
        if tag == 11 then
            acHdsgVoApi:requestGameReward(rCallBack)
        elseif tag == 12 then
            if acHdsgVoApi:getPropNum(addPropItem.key) <= 0 then
                G_showTipsDialog(getlocal("crazytank_material_notenough",{addPropItem.name}))
                do return end
            end
            local function selectHandler(num)
                local function confirm()
                    acHdsgVoApi:requestGameReward(rCallBack, num)
                end
                G_showSureAndCancle2(self.layerNum+2,getlocal("ac_hdsg_resultAddTips",{num}),confirm)
            end
            G_showSelectNumNewSDQuick(self.layerNum+1,selectHandler,addPropItem,math.min(acHdsgVoApi:getPropNum(addPropItem.key),acHdsgVoApi:getGameTimes()),addPropItem,0.4,nil,nil,{titleStr=getlocal("commonPropName_hdsg_p4"),height=710,btnStr=getlocal("use"),dataTb={itemIsNoBg=true,itemIsShowNum=false,sliderPosY=230+90,acHdsgAdd={coinNum=coinNum,scoreNum=scoreNum},}})
        end
    end

    local rewardItem, btnMenu = G_addBtn(titleBgSp, self.layerNum, ccp(0, 0), getlocal("daily_scene_get"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {useBtn6=true, touchNum=6, childNum=10, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    rewardItem:setPosition(self.dialogWidth/2-120, G_getPy(resBgSp1)-G_is5x(85,50))

    local doubleBtnItem = GetButtonItem6("newUI_btn4.png",btnHandler,getlocal("ac_hdsg_resultAdd"),G_getLS(20,16),37)
    doubleBtnItem:setPosition(self.dialogWidth/2+120, G_getPy(rewardItem))
    btnMenu:addChild(doubleBtnItem)
    doubleBtnItem:setTag(12)

    G_addItem(doubleBtnItem, self.layerNum, ccp(G_getW(doubleBtnItem)/2-10, G_getH(doubleBtnItem)+18), 40, addPropItem, {anchorCcp=ccp(1,0.5),touchNum=6,childNum=1,isShowNum=false,isNoBg=true})

    local cur, need = acHdsgVoApi:getPropNum(addPropItem.key), addPropItem.num
    local numLb = G_addLb(doubleBtnItem, ccp(G_getW(doubleBtnItem)/2-10, G_getH(doubleBtnItem)+18), getlocal("ac_redbagback_lb3",{cur, need}), 20, {anchorCcp=ccp(0,0.5),childNum=1})
    if cur < need then
        numLb:setColor(G_ColorRedFlower)
    end
end
