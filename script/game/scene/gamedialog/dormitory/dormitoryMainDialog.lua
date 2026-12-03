dormitoryMainDialog = commonDialog:new()

function dormitoryMainDialog:new(isVisit,uid,sweeped)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.uid = uid
    self.sweeped = sweeped
    G_ap("public/dormitory/dormitoryImage")
    G_ap("public/dormitory/dormitoryImage2")
    
    return nc
end

function dormitoryMainDialog:initTableView()
    self:initTitle()
end

function dormitoryMainDialog:initTitle()
    self.panelLineBg:setVisible(false)
    local bg = G_addSp_noPlist(self.bgLayer,"public/dormitory/dormitory_bkg11.png",ccp(0,G_SH-80),{anchorCcp=ccp(0,1),childNum=1,callFun=function ()
        
    end})
    bg:setTouchPriority(-(self.layerNum-1)*20-4)

    self.mgdLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("dormitory_zmgd",{dormitoryVoApi:getTotalMgd()}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),childNum=3})
    
    -- G_addInfoBtn(self.bgLayer,self.layerNum,ccp(G_SW-60,G_SH-110),4,"dormitory_info",{anchorCcp=ccp(0.5,0.5)})
    local function showInfoHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {}
        for k = 1, 4 do
            table.insert(strTb, getlocal("dormitory_info"..k))
        end
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("ladder_help_subtitle_1_2"), strTb, nil, 23)
    end
    local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfoHandler)
    infoItem:setPosition(G_SW-60,G_SH-110)
    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(btnMenu, 5)

    self.glsdjLb =  G_addWrapLb(self.bgLayer,ccp(G_SW/2,G_SH-108),getlocal("dormitory_glsdj",{dormitoryVoApi:getManagerLv()}),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=ccc3(161,76,25)})

    G_addSp(self.bgLayer,ccp(0,0),"dormitory_bkg2.png",{anchorCcp=ccp(0,0)})

    if dormitoryVoApi:isVisit() == false then
        self.styleNode = CCNode:create()
        self.styleNode:setPosition(0,0)
        self.bgLayer:addChild(self.styleNode,2)
        local initX = 200
        local initY = G_SH-370
        for i=1,4,1 do
            local cb = function()
                dormitoryVoApi:showStyle(self.layerNum+1,CCSizeMake(540,630),self,math.pow(2,i-1))
            end
            local btn,menu = G_addBtn(self.styleNode,self.layerNum,ccp(initX,initY),"","dormitory_bigShipType"..math.pow(2,i-1)..".png","dormitory_bigShipType"..math.pow(2,i-1)..".png",cb,{anchorCcp=ccp(0.5,0.5)})

            menu:setTouchPriority(-(self.layerNum-1)*20-5)
            -- G_addSp(self.styleNode,ccp(initX,initY),"dormitory_shipType"..math.pow(2,i-1)..".png",{anchorCcp=ccp(0.5,0.5),childNum=3})
            initX = initX+80
        end
        local upLvReward = function()
            dormitoryVoApi:showLvUpDialog(self.layerNum+1, CCSizeMake(640, 630),self)
            -- dormitoryVoApi:showRewardPreview(self.layerNum+1, CCSizeMake(640, 720),self)
        end
        local lvUpBtn,lvUpMenu = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW/2+160,G_SH-108),"","dormitory_lvUp.png","dormitory_lvUp.png",upLvReward,{anchorCcp=ccp(0.5,0.5)})
        lvUpMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        G_addSp(self.bgLayer,ccp(320,G_SH-200),"dormitory_attrDi.png",{anchorCcp=ccp(0.5,0.5),childNum=1})

        self.attrNode = CCNode:create()
        self.attrNode:setPosition(0,0)
        self.bgLayer:addChild(self.attrNode,2)
        local attr = dormitoryVoApi:getManagerAttr()
        local posTb = {
            ccp(290,G_SH-210),
            ccp(380,G_SH-200),
            ccp(200,G_SH-230),
            ccp(380,G_SH-230),
            ccp(200,G_SH-260),
            ccp(380,G_SH-260),
            ccp(200,G_SH-290),
            ccp(380,G_SH-290),
        }
        for k,v in pairs(attr) do
            local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
            nameStr:setPosition(posTb[k].x,posTb[k].y)
            self.attrNode:addChild(nameStr,2)
            valueStr:setPosition(posTb[k].x+nameStr:getContentSize().width*0.7,posTb[k].y)
            self.attrNode:addChild(valueStr,2)
            -- G_addLb(self.bgLayer,posTb[k],dormitoryVoApi:getAttUpStr(v),18,{anchorCcp=ccp(0.5,0.5)})
        end
    end
    local visit = function()
        dormitoryVoApi:showVisitDialog(self.layerNum+1,CCSizeMake(540,660),self)
    end
    self.bfBtn,self.bfMenu,self.bfStr = G_addBtn(self.bgLayer,self.layerNum,ccp(60,G_SH-180),getlocal("dormitory_visit"),"dormitory_visit.png","dormitory_visit.png",visit,{anchorCcp=ccp(0.5,0.5)})
    self.bfStr:setPositionY(0)
    self.bfMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    local ware = function()
        dormitoryVoApi:showWareDialog(self.layerNum+1)
    end
    self.ckBtn,self.ckMenu,self.ckStr = G_addBtn(self.bgLayer,self.layerNum,ccp(60,G_SH-280),getlocal("dormitory_ware"),"dormitory_ware.png","dormitory_ware.png",ware,{anchorCcp=ccp(0.5,0.5)})
    self.ckStr:setPositionY(0)
    self.ckMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    local dispatch = function()
        dormitoryVoApi:showDispatchDialog(self.layerNum+1,self)
    end
    self.pqBtn,self.pqMenu,self.pqStr = G_addBtn(self.bgLayer,self.layerNum,ccp(580,G_SH-180),getlocal("dormitory_dispatch"),"dormitory_dispatch.png","dormitory_dispatch.png",dispatch,{anchorCcp=ccp(0.5,0.5)})
    self.pqStr:setPositionY(0)
    self.pqMenu:setTouchPriority(-(self.layerNum-1)*20-5)

    self.redPoint = G_addSp(self.bgLayer,ccp(600,G_SH-160),"newNumBg.png",{noTouch=true,anchorCcp=ccp(0.5,0.5)})
    self.redPoint:setVisible(false)

    local book = function()
        dormitoryVoApi:showBook(self.layerNum+1,CCSizeMake(640,760),self)
    end
    self.tjBtn,self.tjMenu,self.tjStr = G_addBtn(self.bgLayer,self.layerNum,ccp(580,G_SH-280),getlocal("dormitory_book"),"dormitory_book.png","dormitory_book.png",book,{anchorCcp=ccp(0.5,0.5),fsize=G_getLS(22,14)})
    self.tjStr:setPositionY(0)
    self.tjMenu:setTouchPriority(-(self.layerNum-1)*20-5)

    local bottomCb = function()
        if dormitoryVoApi:isVisit() == true then
            if self.sweeped == true then
                G_showTipsDialog(getlocal("dormitory_jryds"))
                do return end
            end
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    dormitoryVoApi:onRefreshData(sData.data.dormitory)
                    dormitoryVoApi:addSweepEffect()
                    print(dormitoryVoApi:getTodayVisitNum())
                    FormatItem2(sData.data.reward,true,true)
                    self.bottomBtn:setEnabled(false)
                    self.bottomLb:setString(getlocal("dormitory_jryds"))
                end
            end
            socketHelper:dormitory_sweep(self.uid,cb)
        else
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    dormitoryVoApi:onRefreshData(sData.data.dormitory)
                    G_showTipsDialog(getlocal("dormitory_yjbfwc"))
                    self.mgdLb:setString(getlocal("dormitory_zmgd",{dormitoryVoApi:getTotalMgd()}))
                    dormitoryVoApi:resetRooms()
                end
            end
            socketHelper:dormitory_assembleAll(cb)
        end
    end
    self.bottomBtn,self.bottomMenu,self.bottomLb = G_addBtn(self.bgLayer,self.layerNum,ccp(320,40),getlocal("dormitory_yjbf"),"newUI_btn4.png","newUI_btn4.png",bottomCb,{anchorCcp=ccp(0.5,0.5)})
    self.roomNode = CCNode:create()
    self.roomNode:setPosition(0,0)
    self.bgLayer:addChild(self.roomNode)

    self.roomState = dormitoryVoApi:getAllRoomState()

    if dormitoryVoApi:isVisit() == true then
        self.ckBtn:setVisible(false)
        self.pqBtn:setVisible(false)
        self.tjBtn:setVisible(false)
        self.bottomLb:setString(getlocal("dormitory_ttds"))
        if self.sweeped == true then
            self.bottomBtn:setEnabled(false)
            self.bottomLb:setString(getlocal("dormitory_jryds"))
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self.roomState = sData.data.dormitory.room
                local othersFurn = sData.data.dormitory.furniture
                dormitoryVoApi:showRooms(self.roomNode,self.layerNum,self.uid,self.roomState,self,othersFurn)
                self.glsdjLb:setString(getlocal("dormitory_glsdj",{sData.data.dormitory.level}))
                self.mgdLb:setString(getlocal("dormitory_zmgd",{dormitoryVoApi:getTotalMgd(sData.data.dormitory.level)}))
            end
        end
        socketHelper:dormitory_getroominfo(self.uid,cb)
    else
        dormitoryVoApi:showRooms(self.roomNode,self.layerNum,nil,self.roomState,self)
    end

    if dormitoryVoApi:isVisit() == false then    
        dormitoryVoApi.mainMgdLb = self.mgdLb
        dormitoryVoApi:setMainDialog(self)
    end
end

function dormitoryMainDialog:refreshAttr()
    self.attrNode:removeAllChildrenWithCleanup(true)
    local attr = dormitoryVoApi:getManagerAttr()
    local posTb = {
        ccp(290,G_SH-200),
        ccp(380,G_SH-200),
        ccp(200,G_SH-230),
        ccp(380,G_SH-230),
        ccp(200,G_SH-260),
        ccp(380,G_SH-260),
        ccp(200,G_SH-290),
        ccp(380,G_SH-290),
    }
    for k,v in pairs(attr) do
        local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
        nameStr:setPosition(posTb[k].x,posTb[k].y)
        self.attrNode:addChild(nameStr,2)
        valueStr:setPosition(posTb[k].x+nameStr:getContentSize().width*0.7,posTb[k].y)
        self.attrNode:addChild(valueStr,2)
        -- G_addLb(self.bgLayer,posTb[k],dormitoryVoApi:getAttUpStr(v),18,{anchorCcp=ccp(0.5,0.5)})
    end
end

function dormitoryMainDialog:tick()
    if self.roomState ~= nil and dormitoryVoApi:isVisit() == false then
        for k,v in pairs(self.roomState) do
            if v.et > 0 and v.unlock == 1 then
                dormitoryVoApi:resetTime()
                break
            end
        end
    end
    if G_isNull(self.redPoint) == false then
        if dormitoryVoApi:dispatchDone() == true or dormitoryVoApi:checkDispatchBoxCanOpen() == true then
            self.redPoint:setVisible(true)
        else
            self.redPoint:setVisible(false)
        end
    end
end

function dormitoryMainDialog:dispose()
    if dormitoryVoApi:isVisit() == false then--本来就在自己家，关闭即退出模块，释放资源
        G_rp("public/dormitory/dormitoryImage")
        G_rp("public/dormitory/dormitoryImage2")
        
    else
        dormitoryVoApi:returnSelf()--回家 
        dormitoryVoApi:resetRooms()
    end
    G_rj("public/dormitory/dormitory_bkg11.png")
end