
-- 活动 海钓时光 垂钓图鉴
acHdsgBookSD=newSmallDialog:new()

function acHdsgBookSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acHdsg/acHdsgFishIconImage1")
    return nc
end

function acHdsgBookSD:initOtherParams(params)
end

function acHdsgBookSD:disposeOther()
    G_rp("public/acHdsg/acHdsgFishIconImage1")
end

function acHdsgBookSD:initContent()

    local tvLayerTb = {}
    local tabNum = 2
    self.tvH = self.conH - 60
    self.tabIdx = 1

    local function initHandler(k)
        if tvLayerTb[k] == nil then
            local layer = CCLayer:create()
            layer:setContentSize(CCSizeMake(self.conW,self.tvH))
            layer:setAnchorPoint(ccp(0,0))
            layer:setPosition(-9999,5)
            layer:setVisible(false)
            self.contentBg:addChild(layer)
            tvLayerTb[k] = layer
            self:initLayer(layer,k)
        end
    end

    local smallTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag-10
        for k,v in pairs(smallTabTb) do
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                self.tabIdx=tabIdx
                v.fontLb:setColor(G_ColorWhite)
            else
                v:setEnabled(true)
                v.fontLb:setColor(G_ColorGray2)
            end
        end
        initHandler(tabIdx)
        for k,v in pairs(tvLayerTb) do
            if k==tabIdx then
                v:setPositionX(0)
                v:setVisible(true)
            else
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end

    local pic1,pic2="newUI_tab_gold_1.png","newUI_tab_gold_2.png"
    local posXTb = G_getIconSequencePosx(2,(self.conW-8)/tabNum,self.conW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do
        local tabItem = CCMenuItemImage:create(pic1, pic2, pic2)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(posXTb[k],self.conH-25)
        tabItem:setTag(k+10)
        -- local tabScaleX = 173/G_getW(tabItem)
        -- tabItem:setScaleX(tabScaleX)
        tabItem:setEnabled(k~=self.tabIdx)
        tabArray:addObject(tabItem)

        local fontLb = G_addWrapLb(tabItem, getCenterPoint(tabItem), getlocal("ac_hdsg_bookTab"..k), G_getLS(22,18), 240,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
        -- fontLb:setScaleX(1/tabScaleX)
        tabItem.fontLb = fontLb

        smallTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(tabMenu,1)

    onClickTab(self.tabIdx + 10)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acHdsgBookSD:initLayer(layer,tabIdx)

    local cellWidth = self.conW
    local cellHeight = 177
    local dataList = acHdsgVoApi:getBookList(tabIdx)
    local rowNum = 4
    local posXTb = G_getIconSequencePosx(2,130,cellWidth/2,rowNum)
    local cellNum = math.ceil(SizeOfTable(dataList)/rowNum)
    local tvHeight = self.tvH - 5 - 15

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
                local cellKey = dataList[cellIdx]
                if cellKey then

                    local cellData = acHdsgVoApi:getFishCfg(cellKey)

                    local function clickHandler()
                        if rwdTv and rwdTv:getScrollEnable()==true and rwdTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            local function rwdCallBack()
                                if self:checkLayerValid() == false then
                                    do return end
                                end
                                rwdTv:reloadData()
                            end
                            acHdsgVoApi:showBookDetailSD(self.layerNum+1, self, cellKey, 1, rwdCallBack)
                        end
                    end

                    local bgSp = G_addSp(cell, ccp(posXTb[i],cellHeight/2), "acHdsg_bookCell.png", {layerNum=self.layerNum, touchNum=3, callFun=clickHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})

                    if acHdsgVoApi:checkBookCanFirstRwd(cellKey) == true then
                        G_addRedPointSp(bgSp, ccp(G_getW(bgSp)-12,G_getH(bgSp)-10))
                    end

                    G_addSp(bgSp, ccp((G_getW(bgSp)-3)/2, 90), acHdsgVoApi:getFishPhotoStr(cellKey, true), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})

                    -- 星级
                    if cellData.s then
                        local starPosXTb = G_getIconSequencePosx(1,23,10,cellData.s)
                        for i = 1, cellData.s, 1 do
                            G_addSp(bgSp, ccp(starPosXTb[i], G_getH(bgSp)-13), "acHdsg_star.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1, scale=0.4})
                        end
                    end

                    G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, 20), acHdsgVoApi:getFishNameStr(cellKey), G_getLS(18,15), G_getW(bgSp)-10, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=3})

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
    rwdTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,tvHeight),nil)
    rwdTv:setPosition(0,15)
    rwdTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    rwdTv:setMaxDisToBottomOrTop(50)
    layer:addChild(rwdTv)
end



