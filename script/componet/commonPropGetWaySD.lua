-- 通用的 获取道具途径的弹板
commonPropGetWaySD=newSmallDialog:new()

function commonPropGetWaySD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function commonPropGetWaySD:disposeOther()
    
end

function commonPropGetWaySD:initOtherParams(params)
    if params then
        if params.propItem then
            self.propItem = params.propItem
        end
        if params.wayList then
            self.wayList = params.wayList
        end
    end
end

function commonPropGetWaySD:initContent()

    self.wayCfg = {
        vipShop = { title=getlocal("vipShop2_title"), gotoKey="vipShop", },
        dailyTask = { title=getlocal("dailyTaskPage"), gotoKey="da", },
        gemsShop = { title=getlocal("crazytank_shop_tab2"), gotoKey="gemsShop", params={tabIdx=4}},
    }

    -- 顶上的道具展示
    local iconSize = 80
    local pIcon = G_addItem(self.contentBg, self.layerNum, ccp(50,self.conH-50), iconSize, self.propItem, {showFdj=true,anchorCcp=ccp(0,1),touchNum=6,isShowNum=false, childNum=2})

    local pName = G_addWrapLb(self.contentBg, ccp(pIcon:getPositionX()+iconSize+20, pIcon:getPositionY()), self.propItem.name, G_getLS(20, 18), 300, {anchorCcp=ccp(0,1), lbType="left", lbTypeV="top", childNum=2}) -- 名字

    local function getNumCallBack(numTb)
        local propNum = numTb[1]
        if propNum and propNum>=0 then
            G_addLb(self.contentBg, ccp(pName:getPositionX(), pIcon:getPositionY()-iconSize), getlocal("ac_qgjz_lb1", {FormatNumber(propNum)}), G_getLS(20, 18), {anchorCcp=ccp(0, 0), childNum=2}) -- 拥有数量
        end
    end
    G_getModuleNumByItemId({self.propItem},getNumCallBack)

    self.cellHeight = 125
    self.tvNum = SizeOfTable(self.wayList)

    local tvH = self.conH - 200
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.conW, tvH),nil)
    self.tv:setPosition(ccp(0, 0))
    self.tv:setMaxDisToBottomOrTop(50)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(self.tv, 2)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg)-200, G_getPy(self.contentBg)-G_getH(self.contentBg)}, 5}
end

function commonPropGetWaySD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.conW, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellKey = self.wayList[idx + 1]
        local cfg = self.wayCfg[cellKey]

        -- 背景
        local function jumpCall()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                
                G_closeAllCommonDialog()
                G_closeAllSmallDialog()
                G_goToDialog(cfg.gotoKey, 3, nil, cfg.params)
            end
        end

        local cellBg = G_addScale9Sp(cell, ccp(self.conW/2, self.cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,self.cellHeight-8), {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=jumpCall, childNum=1, touchNum=3})

        local titleBgSp = G_addSp(cellBg, ccp(G_getW(cellBg)*0.5,G_getH(cellBg)), "newUI_titleBkg3.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,1)})

        G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), cfg.title, G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})

        G_addSp(cellBg, ccp(G_getW(cellBg)-20,G_getH(cellBg)/2), "newUI_goto.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,0.5)})

        -- 描述
        local descStr = cfg.desc or getlocal("commonPropGetWayDesc",{cfg.title, self.propItem.name})
        G_addWrapLb(cellBg, ccp(25, G_getH(cellBg)-50), descStr, G_getLS(20,16), self.conW-100, {anchorCcp=ccp(0,1), lbType="left", lbTypeV="top", childNum=1})

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end