-- 海底蓝洞 Buff预览小界面
blueCaveBuffDisplaySD=newSmallDialog:new()

function blueCaveBuffDisplaySD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    
	return nc
end

function blueCaveBuffDisplaySD:disposeOther()

end

function blueCaveBuffDisplaySD:initOtherParams(params)
end

function blueCaveBuffDisplaySD:initContent()
    
    local selectTabIdx = 1
    local smallTabTb = {}
    local tvLayerTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag-10
        for k,v in pairs(smallTabTb) do
            local lb = tolua.cast(v:getChildByTag(37),"CCLabelTTF")
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                selectTabIdx=tabIdx
                if lb then
                    lb:setColor(G_tabTitleColorSelected)
                end
            else
                v:setEnabled(true)
                if lb then
                    lb:setColor(G_tabTitleColorUnselected)
                end
            end
        end

        if tvLayerTb[tabIdx] == nil then
            local layer = self:getLayer(tabIdx)
            layer:setPosition(0, 0)
            self.contentBg:addChild(layer, 2)
            tvLayerTb[tabIdx] = layer
        else
            local layer = tvLayerTb[tabIdx]
            if G_isNull(layer) == false then
                layer:setPosition(0, 0)
                layer:setVisible(true)
            end
        end

        for k,v in pairs(tvLayerTb) do
            if k~=tabIdx then
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end
    
    local tabNum = 3
    local posXTb = G_getIconSequencePosx(2,170,self.conW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do
        local tabItem = CCMenuItemImage:create("newUI_tab_gold_1.png", "newUI_tab_gold_2.png","newUI_tab_gold_2.png")
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(posXTb[k],self.conH-35)
        tabItem:setTag(k+10)
        tabItem:setEnabled(k~=selectTabIdx)
        tabItem:setScaleX(0.64)
        tabArray:addObject(tabItem)

        local lb = G_addWrapLb(tabItem, getCenterPoint(tabItem), getlocal("blueCave_buffClass"..k), G_getLS(20,16), 195,{tag=37,anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",fColor=G_tabTitleColorUnselected})
        lb:setScaleX(1/0.64)

        smallTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(tabMenu,1)   
    
    onClickTab(11)
end

function blueCaveBuffDisplaySD:getBuffList(bType)
    local bRet = {}
    local cfg = blueCaveVoApi:getCfg("buffShowList")
    for k, v in pairs(cfg) do
        if v.showTab == bType then
            local tmp = G_clone(v)
            tmp.key = k
            table.insert(bRet, tmp)
        end
    end
    local function sortFunc(a, b)
        if a and b and a.index and b.index then
            return a.index < b.index
        end
        return false
    end
    table.sort(bRet, sortFunc)
    return bRet
end

function blueCaveBuffDisplaySD:getLayer(bType)

    local layerHeight = self.conH - 65

    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(self.conW, layerHeight))
    layer:setAnchorPoint(ccp(0, 0))

    local cellHeight = 120
    local dataList = self:getBuffList(bType)
    local tvNum = #dataList
    local listTv = nil
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then

            local cell=CCTableViewCell:new()
            cell:autorelease()

            G_addScale9Sp(cell, ccp(self.conW*0.5, cellHeight*0.5), "newUI_bkg6.png", CCRect(14, 14, 1, 1), CCSizeMake(self.conW-20, cellHeight-6), {anchorCcp=ccp(0.5,0.5), childNum=1})

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]

            local buffHeight = 90
            local buffIconSp = blueCaveVoApi:getBuffIconSp(cellData.key)
            buffIconSp:setPosition(25, cellHeight/2)
            buffIconSp:setAnchorPoint(ccp(0, 0.5))
            buffIconSp:setScale(buffHeight/buffIconSp:getContentSize().height)
            cell:addChild(buffIconSp, 1)

            local leftNum, maxNum = blueCaveVoApi:getShowBuffLeftNum(cellData.key)

            G_addWrapLb(cell, ccp(G_getPx(buffIconSp)+buffHeight+20, G_getPy(buffIconSp)+buffHeight/2-3), getlocal("ac_jtczyl_lb2",{leftNum, maxNum}), G_getLS(20,16), 380,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top", childNum=1, fColor=G_ColorYellowPro})

            G_addWrapLb(cell, ccp(G_getPx(buffIconSp)+buffHeight+20, G_getPy(buffIconSp)-buffHeight/2+3), blueCaveVoApi:getBuffDescStr(cellData.key), G_getLS(20,16), 380,{anchorCcp=ccp(0,0),lbType="left",lbTypeV="bottom", childNum=1})
        
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.conW, layerHeight - 6),nil)
    listTv:setPosition(0, 3)
    listTv:setMaxDisToBottomOrTop(50)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    layer:addChild(listTv,2)

    return layer
end