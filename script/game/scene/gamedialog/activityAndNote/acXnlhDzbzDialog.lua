acXnlhDzbzDialog = smallDialog:new()

function acXnlhDzbzDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acXnlhDzbzDialog:init(layerNum, dialogSize, acDialog, teamidx)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.teamidx = teamidx

    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_xnlh_dzbz"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addLb(self.bgLayer,ccp(270,self.bgSize.height-70),getlocal("ac_xnlh_dzbzDesc"),20,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})

    local boxList = G_clone(cfg.numrewardList)
    local buyed = {0,0,0,0,0,0,0}
    local myteam = acXnlhVoApi:getMyTeams()
    for k,v in pairs(myteam) do
        if v.boxid ~= 0 then
            buyed[v.boxid] = 1
        end
    end
    local comp = function(a,b)
        if buyed[a.num] ~= buyed[b.num] then
            return buyed[a.num] < buyed[b.num]
        end
        return a.num < b.num
    end
    table.sort(boxList,comp)

    self.selected = 0
    self.choosedList = {}

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #boxList
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(170,540)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local selectGift = function()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local boxcfg = boxList[idx+1]
                    if buyed[boxcfg.num] == 1 then
                        G_showTipsDialog(getlocal("ac_xnlh_ygm"))
                        do return end
                    end
                    self.selected = idx+1
                    for k,v in pairs(self.choosedList) do
                        if idx+1 == k then
                            v:setVisible(true)
                        else
                            v:setVisible(false)
                        end
                    end
                    print("定制礼盒"..self.selected)
                end
            end
            -- local bg = G_addBtn(cell,self.layerNum,ccp(100,310),"","ac_xnlh_chooseBg.png","ac_xnlh_chooseBg.png",selectGift,{anchorCcp=ccp(0.5,0.5)})
            local bg = G_addScale9Sp(cell,ccp(100,310),"ac_xnlh_chooseBg.png",CCRect(10,10,1,1),CCSizeMake(160,540),{anchorCcp=ccp(0.5,0.5),touchNum=7,callFun=selectGift,layerNum=self.layerNum})
            self.choosedList[idx+1] = G_addScale9Sp(cell,ccp(100,310),"ac_xnlh_chooseBg1.png",CCRect(10,10,1,1),CCSizeMake(160,540),{anchorCcp=ccp(0.5,0.5)})
            self.choosedList[idx+1]:setVisible(false)

           

            local boxcfg = boxList[idx+1]
            if buyed[boxcfg.num] == 1 then
                G_addSp(cell,ccp(100,540),"ac_xnlh_dzhead.png",{anchorCcp=ccp(0.5,1),noTouch=true,isGray=true})
                G_addSp(cell,ccp(100,450),"ac_xnlh_box"..boxcfg.num..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.56,isGray=true})
            else
                G_addSp(cell,ccp(100,540),"ac_xnlh_dzhead.png",{anchorCcp=ccp(0.5,1),noTouch=true})
                G_addSp(cell,ccp(100,450),"ac_xnlh_box"..boxcfg.num..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.56})
            end

            G_addWrapLb(cell,ccp(100,390),getlocal("ac_xnlh_kxfw"),20,160,{anchorCcp=ccp(0.5,0.5),lbType="center"})

            local type = boxcfg.giftType
            if type == 1 then
                local midx = boxcfg.rechargeCN
                if G_isGermony() == true then
                    midx = boxcfg.rechargeGem
                end
                local moneyNum,mType = G_getMoneyName(midx)
                G_addLb(cell,ccp(100,520),getlocal("ac_dybjj_lb1",{moneyNum,mType}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
            elseif type == 2 then
                G_addSp(cell,ccp(70,520),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
                G_addLb(cell,ccp(120,520),FormatNumber(boxcfg.price),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
            elseif type == 3 then
                G_addSp(cell,ccp(70,520),"newUI_resIcon_gold.png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
                G_addLb(cell,ccp(120,520),FormatNumber(boxcfg.price),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
            end

            local reward = FormatItem(boxcfg.r)

            for k,v in pairs(reward) do
                G_addItem(cell,self.layerNum,ccp(k%2==0 and 135 or 65,410-80*math.ceil(k/2)),60,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=8})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end

    local hd1 = LuaEventHandler:createHandler(cb1)
    self.tv = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(520,540),nil)
    self.tv:setPosition(10,90)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.bgLayer:addChild(self.tv)

    local dzlp = function()
        if self.selected == 0 then
            G_showTipsDialog(getlocal("ac_xnlh_qxxzlh"))
            do return end
        end
        require("luascript/script/game/scene/gamedialog/activityAndNote/acXnlhDzlpDialog")
        local sd = acXnlhDzlpDialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,750),self,nil,boxList[self.selected].num,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,70),getlocal("ac_xnlh_dzlp"),"newUI_btn5.png","newUI_btn5.png",dzlp,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end