acYxrhlSelectSD=newSmallDialog:new()

function acYxrhlSelectSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectIdx = 1
    nc.skillIconTb = {}

    return nc
end

function acYxrhlSelectSD:disposeOther()

end

function acYxrhlSelectSD:initOtherParams(params)
    if params then
        if params.sdCallfun then
            self.sdCallfun = params.sdCallfun
        end
    end
end

function acYxrhlSelectSD:initContent()
    local vo = acYxrhlVoApi:getAcVo()
    local cfg = acYxrhlVoApi:getCfg()
    self.selectIdx = tonumber(G_getCache("ac_yxrhl_select_idx"..vo.st)) or 1

    local tvBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
    tvBgSp:setContentSize(CCSize(self.conW,self.conH-100))
    tvBgSp:setAnchorPoint(ccp(0.5, 1))
    tvBgSp:setPosition(self.conW / 2, self.conH)
    self.contentBg:addChild(tvBgSp)

    local listTv
    local cellWidth = G_getW(tvBgSp)
    local rowNum = 4
    local iconWidth = 100
    local cellHeight = 170
    local posXTb = G_getIconSequencePosx(1,(cellWidth-30)/rowNum,30,rowNum)
    local rewardList = FormatItem(cfg.choosepool, true, true)
    local cellNum = math.ceil(SizeOfTable(rewardList)/rowNum)
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function clickCheck(p1,p2,tag)
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                print("tag === ",tag)
                local index = tag - 100
                self.skillIconTb[self.selectIdx]:setVisible(false)
                self.skillIconTb[index]:setVisible(true)
                self.selectIdx = index
            end

            for k = 1, rowNum, 1 do
                local index = idx * rowNum + k
                local cellData = rewardList[index]
                if cellData then
                    local itemIconSp,itemIconScale = G_addItem(cell, self.layerNum, ccp(posXTb[k],cellHeight-55), iconWidth, cellData, {anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
                    G_addSp(cell, ccp(G_getPx(itemIconSp)+iconWidth/2,30), "newUI_select2.png", {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3, tag=(100+index), callFun=clickCheck})
                    local checkSp = G_addSp(cell, ccp(G_getPx(itemIconSp)+iconWidth/2,30), "newUI_select1.png", {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})
                    checkSp:setVisible(self.selectIdx==index)
                    self.skillIconTb[index] = checkSp
                end
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,G_getH(tvBgSp)-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(50)
    tvBgSp:addChild(listTv)

    local function clickOkHandler()
        G_setCache("ac_yxrhl_select_idx"..vo.st, self.selectIdx)
        if self.sdCallfun then
            self.sdCallfun()
        end
        self:close()
    end

    local okItem,okMenu = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2,36), getlocal("ac_zzft_lb_btnSelect"), "newUI_btn5.png", "newUI_btn5.png", clickOkHandler, {fsize=G_getLS(20,16), anchorCcp=ccp(0.5,0.5), childNum=1,touchNum=6})

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {tvBgSp:getPositionY(), tvBgSp:getPositionY()-tvBgSp:getContentSize().height}, 5}

    G_addWrapLb(self.contentBg, ccp((self.conW-500)*0.5, 80), getlocal("ac_yxrhl_select_desc"), 20, 500, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorOrange})
end





