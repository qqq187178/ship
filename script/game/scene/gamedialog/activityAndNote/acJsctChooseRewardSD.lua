acJsctChooseRewardSD=newSmallDialog:new()

function acJsctChooseRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 525
    self.tableData = nil;
    self.isClick = true
    self.selectedTabIndex = 0
    self.selSpArr = {}
	return nc
end

function acJsctChooseRewardSD:initContent()
    local tvpY = 110
	-- 页签按钮
    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.dialogHeight - 50, tvpY},8}
    self.vo = acJsctVoApi:getAcVo()
    self.tableData = acJsctVoApi:getCurChooseRewardData(self.dataTb.idx)
    local function callBack(...)
        return self:eventHandler(...)
    end

    if self.vo.cr[self.dataTb.idx] ~= 0 then
        self.selectedTabIndex = self.vo.cr[self.dataTb.idx]
    end

    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,340),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.tv:setPosition(ccp(0,tvpY))
    self.bgLayer:addChild(self.tv)

    --选择奖励按钮
    local function chooseReward()
        if not self.isClick then
            return 
        end
        if self.selectedTabIndex == 0 then
            G_showTipsDialog(getlocal("ac_jsct_choose_RewardTips"))
            return 
        end
        local function chooseRewardBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jsct then
                acJsctVoApi:updateData(sData.data.jsct)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    self.isClick = false
                    if self.dataTb.okCallBack then
                        self.dataTb.okCallBack()
                    end
                    self:close()
                end
            end
        end
        socketHelper:jsct_choose(self.dataTb.idx,self.selectedTabIndex,chooseRewardBack)
    end
    G_addBtn(self.bgLayer,self.layerNum + 1,ccp(self.dialogWidth / 2,70),getlocal("ac_zzft_lb_btnSelect"),"newUI_btn5.png","newUI_btn5.png",chooseReward,{anchorCcp = ccp(0.5,0.5),touchNum = 30})
    
    self:refreshItem(self.selectedTabIndex)
end

function acJsctChooseRewardSD:eventHandler(handler,fn,idx,cel)
    local rankList = self.tableData
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(524, 160)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local itemW1 = 100
        local mid = 28
        local sc = 28
        local cellIndex = idx + 1
        local cellData = rankList[idx + 1]
        if cellData then
            local posXTb = G_getIconSequencePosx(1,itemW1 + mid,sc + itemW1 / 2,SizeOfTable(cellData))
            for key, value in pairs(cellData) do
                local icon,iconScale = G_getItemIcon(value,itemW1,true,self.layerNum + 10)
                icon:setTouchPriority(-(self.layerNum-1)*20-6)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(posXTb[key],100)
                cell:addChild(icon)

                local numLb=GetTTFLabel("x"..FormatNumber(value.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)

                local function callFun(p1,p2,idx)
                    self.selectedTabIndex = idx
                    self:refreshItem(idx)
                end
                local index = value.sortId
                local sp_sel = G_addSp(cell,ccp(posXTb[key],18),"newUI_check_1.png",{layerNum = self.layerNum,callFun = callFun,anchorCcp = ccp(0.5,0.5),tag = index})
                self.selSpArr[index] = {sp_sel = sp_sel }
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acJsctChooseRewardSD:refreshItem(idx)
    for k,v in pairs(self.selSpArr) do
        if k == idx then
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newUI_check_2.png")
            v.sp_sel:setDisplayFrame(frame)
        else
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newUI_check_1.png")
            v.sp_sel:setDisplayFrame(frame)
        end
    end
end


function acJsctChooseRewardSD:dispose()
   
end




