
-- 军团研发 对撞奖励预览
acJtyfRwdDisplaySD=newSmallDialog:new()

function acJtyfRwdDisplaySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJtyfRwdDisplaySD:dispose()
end

function acJtyfRwdDisplaySD:initOtherParams(params)
end

function acJtyfRwdDisplaySD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acJtyfRwdDisplaySD:initLayer(layer)

    local tvBgSp = G_addScale9Sp(layer, ccp(self.conW/2, self.conH), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-16,self.conH-10), {anchorCcp=ccp(0.5,1), childNum=1})

    local bottomBg = G_addSp(tvBgSp, ccp(G_getW(tvBgSp)/2,G_getH(tvBgSp)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    G_addWrapLb(bottomBg, ccp(G_getW(bottomBg)/2,G_getH(bottomBg)/2), getlocal("ac_jtyf_lotteryRwd"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local rowNum = 5
    local posXTb = G_getIconSequencePosx(2,100,G_getW(tvBgSp)/2,rowNum)
    local dataList1 = FormatItem(acJtyfVoApi:getCfg("p1"),nil,true)
    local dataNum1 = #dataList1
    local dataList2 = FormatItem(acJtyfVoApi:getCfg("p2"),nil,true)
    local dataNum2 = #dataList2
    local cellNum1 = math.ceil(dataNum1 / rowNum)
    local cellNum2 = math.ceil(dataNum2 / rowNum)
    local function getCellHeight(idx)
        if idx == 0 or idx == cellNum1 then
            return 100 + 40
        end
        return 100
    end

    local initNum = 0
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum1 + cellNum2
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(G_getW(tvBgSp), getCellHeight(idx))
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

            local cellHeight = getCellHeight(idx)
            if idx == 0 or idx == cellNum1 then
                local titleStr = idx == 0 and getlocal("ac_cszx_sjhdyxjl") or getlocal("ac_jtyf_lotteryTitle2")
                G_addWrapLb(cell, ccp(G_getW(tvBgSp)/2,cellHeight-10), titleStr, G_getLS(20,16), self.conW-50, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
            end

            for i = 1, rowNum, 1 do
                local cellIdx = initNum + 1
                local cellData = cellIdx <= dataNum1 and dataList1[cellIdx] or dataList2[cellIdx-dataNum1]
                if cellData then

                    G_addItem(cell, self.layerNum, ccp(posXTb[i],50), 80, cellData, {callFun=checkTvScroll,anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true,showFdj=true})

                    initNum = initNum + 1

                    if cellIdx == dataNum1 then
                        do break end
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(tvBgSp),G_getH(tvBgSp)-30-5),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    tvBgSp:addChild(listTv)
end


