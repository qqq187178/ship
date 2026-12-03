-- 汤圆抽奖 选择奖励小面板
acTycjSelectRewardSD=newSmallDialog:new()

function acTycjSelectRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectIdx = nil
    nc.skillIconTb = {}

    return nc
end

function acTycjSelectRewardSD:disposeOther()

end

function acTycjSelectRewardSD:initOtherParams(params)
    if params then
        if params.tycjSelectKey then
            self.tycjSelectKey = params.tycjSelectKey
        end
        if params.tycjSelectCallBack then
            self.tycjSelectCallBack = params.tycjSelectCallBack
        end
    end
end

function acTycjSelectRewardSD:initContent()

    local tvBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
    tvBgSp:setContentSize(CCSize(self.conW,self.conH-100))
    tvBgSp:setAnchorPoint(ccp(0.5, 1))
    tvBgSp:setPosition(self.conW / 2, self.conH)
    self.contentBg:addChild(tvBgSp)

    local function clickCheck(p1,p2,tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print("tag === ",tag)
        local index = tag - 100
        if self.selectIdx == index then
            do return end
        end
        if self.skillIconTb[self.selectIdx] and tolua.isnull(self.skillIconTb[self.selectIdx]) == false then
            self.skillIconTb[self.selectIdx]:setVisible(false)
        end
        self.selectIdx = index
        if self.skillIconTb[index] and tolua.isnull(self.skillIconTb[index]) == false then
            self.skillIconTb[index]:setVisible(true)
        end
    end

    local listTv
    local cellWidth = G_getW(tvBgSp)
    local rowNum = 4
    local iconWidth = 100
    local cellHeight = 170
    local posXTb = G_getIconSequencePosx(1,(cellWidth-30)/rowNum,30,rowNum)
    local rewardList = acTycjVoApi:getSelectRewardCfg(self.tycjSelectKey)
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

            for k = 1, rowNum, 1 do
                local index = idx * rowNum + k
                local cellData = rewardList[index]
                if cellData then
                    local itemIconSp,itemIconScale = G_addItem(cell, self.layerNum, ccp(posXTb[k],cellHeight-55), iconWidth, cellData, {anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
                    G_addSp(cell, ccp(G_getPx(itemIconSp)+iconWidth/2,30), "newUI_select2.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3, tag=(100+index), callFun=clickCheck})
                    local checkSp = G_addSp(cell, ccp(G_getPx(itemIconSp)+iconWidth/2,30), "newUI_select1.png", {anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})
                    local isSelected = acTycjVoApi:checkSelectRewardFlag(self.tycjSelectKey,index)
                    checkSp:setVisible(isSelected)
                    if isSelected then
                        self.selectIdx = index
                    end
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
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.selectIdx == nil then
            G_showTipsDialog(getlocal("acTycj_selectRwdPrompt"),28)
            do return end
        end
        local selectIdxList = {}
        selectIdxList[self.tycjSelectKey] = self.selectIdx
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acTycjVoApi:updateSpecialData(sData.data.tycj)
                if self.tycjSelectCallBack then
                    self.tycjSelectCallBack()
                end
                self:close()
            end
        end
        socketHelper:acTycj_choose(requestCallBack,selectIdxList)
    end

    local okItem,okMenu = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2,40), getlocal("ac_zzft_lb_btnSelect"), "newUI_btn5.png", "newUI_btn5.png", clickOkHandler, {fsize=G_getLS(20,16), anchorCcp=ccp(0.5,0.5), childNum=1,touchNum=6})

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {tvBgSp:getPositionY(), tvBgSp:getPositionY()-tvBgSp:getContentSize().height}, 5}
end




