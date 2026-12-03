-- 海底蓝洞 奖励预览小界面
-- dType: 1=排行 2=关卡
blueCaveRewardDisplaySD=newSmallDialog:new()

function blueCaveRewardDisplaySD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.dType = 2

    G_ap("public/acJtzdy/acJtzdyImage")
	return nc
end

function blueCaveRewardDisplaySD:disposeOther()
    G_rp("public/acJtzdy/acJtzdyImage")
end

function blueCaveRewardDisplaySD:initOtherParams(params)
    if params and params.dType then
        self.dType = params.dType
    end
end

function blueCaveRewardDisplaySD:getRewardData()
    local bRet = {}
    if self.dType == 1 then
        bRet = blueCaveVoApi:getCfg("rankList")
    else
        local cfg = blueCaveVoApi:getCfg("levelList")
        for k, v in pairs(cfg) do
            if v.r then
                table.insert(bRet, v)
            end
        end
    end
    return bRet
end

function blueCaveRewardDisplaySD:initContent()
    local cellHeight = 150
    local dataList = self:getRewardData()
    local tvNum = SizeOfTable(dataList)
    local listTv = nil
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            
            local cellBg = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(self.conW-8, cellHeight-10), {anchorCcp=ccp(0.5, 0.5), childNum=1})

            local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)
            local titlePic = "newUI_titleBkg3.png"
            if self.dType == 1 and idx < 3 then
                titlePic = "acJtzdy_rankRwdBg"..cellIdx..".png"
            end
            local titleBg = G_addSp(cellBg, ccp(bgWidth/2, bgHeight), titlePic, {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
            local titleStr = ""
            if self.dType == 1 then
                if cellData.rank[1] == cellData.rank[2] then
                    titleStr = getlocal("ac_zlcb_pmjl1", {cellData.rank[1]})
                else
                    titleStr = getlocal("ac_zlcb_pmjl2", cellData.rank)
                end
            else
                titleStr = getlocal("blueCave_deep",{cellData.floor})
            end
            local titleLb = G_addLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), titleStr, G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum=1})

            local rwdTb = FormatItem(cellData.r, nil, true)
            local rwdNum = #rwdTb
            local posXTb = G_getIconSequencePosx(2,100,self.conW/2,rwdNum) 
            for k, v in pairs(rwdTb) do
                G_addItem(cellBg, self.layerNum, ccp(posXTb[k],60), 80, v, {touchNum=3,callFun=checkTvScroll,isShowNum=true,showFdj=v.type=="p",anchorCcp=ccp(0.5,0.5),childNum=1})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.conW, self.conH - 70),nil)
    listTv:setPosition(0, 10)
    listTv:setMaxDisToBottomOrTop(50)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(listTv,2)

    G_addWrapLb(self.contentBg, ccp(self.conW/2,self.conH-25), getlocal("dockRefit_rwdDisplayTopDesc"), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
end