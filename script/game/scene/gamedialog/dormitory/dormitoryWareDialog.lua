dormitoryWareDialog = commonDialog:new()

function dormitoryWareDialog:new(callBack)
    local nc={

    }
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer = nil
    self.layerNum = nil

    G_ap("public/acElslpd/acElslpd")
    return nc
end

function dormitoryWareDialog:dispose()
    G_rp("public/acElslpd/acElslpd")
end

function dormitoryWareDialog:initTableView()
    self:initTitle()
end

function dormitoryWareDialog:initTitle()
    self.panelLineBg:setVisible(false)

    self.curTab = 1

    local btnStrTb = {
        {tabText = getlocal("dormitory_furniture")},
        {tabText = getlocal("dormitory_frag")},
        {tabText = getlocal("dormitory_prop")},
    }

    local tabCb = function(idx)
        self.curTab = idx
        self:changeTab()
    end
    local multiTab = G_createMultiTabbed(btnStrTb, tabCb, "tabBtnSmall.png", "tabBtnSmall_Selected.png", 5,22,{col1=ccc3(183,247,255),col2=ccc3(112,148,163)})
    multiTab:setTabTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiTab:setTabPosition(18, G_SH - 160)
    multiTab:setParent(self.bgLayer, 2)

    self.sel1 = 0
    self.sel2 = 0
    self.sel3 = 0
    self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3)

    self.boxNode = CCNode:create()
    self.boxNode:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.boxNode)

    local idTb = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
    local typeList = dormitoryVoApi:getCanChooseTypeList(0)
    local cb1 = function(selectIdx)
        self.sel1 = selectIdx - 1
        self:changeTab()
    end
    self.box1 = G_createComboBoxBtn("",typeList,cb1,self.layerNum,1,idTb,160,false,1,1,{pos={60,G_SH-200},parent=self.boxNode,showProNum=2})

    local qualityList = dormitoryVoApi:getCanChooseQualityList()
    local cb2 = function(selectIdx)
        self.sel2 = selectIdx - 1
        self:changeTab()
    end
    self.box2 = G_createComboBoxBtn("",qualityList,cb2,self.layerNum,1,idTb,160,false,1,1,{pos={240,G_SH-200},parent=self.boxNode,showProNum=2})
    
    local styleList = dormitoryVoApi:getCanChooseStyleList()
    local cb3 = function(selectIdx)
        self.sel3 = selectIdx - 1
        self:changeTab()
    end
    self.box3 = G_createComboBoxBtn("",styleList,cb3,self.layerNum,1,idTb,160,false,1,1,{pos={420,G_SH-200},parent=self.boxNode,showProNum=2})

    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end

    local getLen = function()
        return math.ceil(#self.list/5)
    end
    
    self.tv = G_addTv(self.bgLayer,ccp(0,100),self.layerNum,CCSizeMake(640,G_SH-330),callFunc,callFun2,118,1,{anchorCcp=ccp(0,0),getLenFun=getLen})

    self.nullTip = G_addWrapLb(self.bgLayer,ccp(320,600),getlocal("dormitory_zwglwp"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    local fjCb = function()
        dormitoryVoApi:showYjfj(self.layerNum+1,CCSizeMake(540,700),self)
    end
    self.fjBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW/2,50),getlocal("dormitory_yjfj"),"newUI_btn4.png","newUI_btn4.png",fjCb,{anchorCcp=ccp(0.5,0.5)})

    self.maxTipLb = G_addLb(self.bgLayer,ccp(400,50),getlocal("dormitory_rlsx",{#self.list,dormitoryVoApi:getFurnLimit()}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    multiTab:tabClick(1)
end

function dormitoryWareDialog:changeTab()
    if self.curTab == 3 then
        self.boxNode:setPosition(9999,0)
        self.tv:setPosition(0,50)
        self.tv:setViewSize(CCSizeMake(640,G_SH-230))
    else
        self.boxNode:setPosition(0,0)
        self.tv:setPosition(0,100)
        self.tv:setViewSize(CCSizeMake(640,G_SH-330))
    end
    if self.curTab == 1 then
        self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3)
        self.fjBtn:setVisible(true)
    elseif self.curTab == 2 then
        self.list = dormitoryVoApi:getScreenedFrag(self.sel1,self.sel2,self.sel3)
        self.fjBtn:setVisible(false)
    else
        self.list = {}
        for k,v in pairs(dormitoryVoApi:getAllProps()) do
            table.insert(self.list,{v.key,v.value})
        end
        local comp = function(a,b)
            return tonumber(RemoveFirstChar(a[1])) < tonumber(RemoveFirstChar(b[1]))
        end
        table.sort(self.list,comp)
        self.fjBtn:setVisible(false)
    end
    self.tv:reloadData()
    if #self.list == 0 then
        self.nullTip:setVisible(true)
    else
        self.nullTip:setVisible(false)
    end

    self.maxTipLb:setString(getlocal("dormitory_rlsx",{#self.list,dormitoryVoApi:getFurnLimit()}))
end

function dormitoryWareDialog:tvHandler(cell,idx,cellH)
    for i=1,5,1 do
        if self.curTab == 1 then
            local furn = self.list[idx*5+i]
            if furn == nil then
                break
            end
            local cb = function()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local height = 420
                    local vo = dormitoryVoApi:getFurnVoById(furn.id)
                    local cfg = dormitoryVoApi:getFurnCfgById(vo.FID)
                    if cfg.quality == 6 then
                        height = 780
                    end
                    local source = 3
                    if vo.isUsed == true then
                        source = 2
                    end
                    local room,pos
                    if vo.isUsed then
                        room = vo.room
                        local roomState = dormitoryVoApi:getRoomState(vo.room)
                        for k,v in pairs(roomState.furniture) do
                            if v == furn.id then
                                pos = k
                            end
                        end
                    end
                    dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,height),self,furn.id,source,room,pos)
                end
                -- self:close()
            end
            local pic = dormitoryVoApi:getFurnWhenSelect(furn.id,cb)
            pic:setPosition(126*i-58,55)
            pic:setAnchorPoint(ccp(0.5,0.5))
            pic:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(pic)
        -- elseif self.curTab == 2 then
        --     local data = self.list[idx*5+i]
        --     if data == nil then
        --         break
        --     end
        --     local id = data[1]
        --     local num = data[2]
        --     local item = {dormitory={{}}}
        --     item.dormitory[1][""..id] = num
        --     local reward = FormatItem(item)[1]
        --     G_addItem(cell,self.layerNum,ccp(110*i-20,55),100,reward,{anchorCcp=ccp(0.5,0.5)})
        else
            local data = self.list[idx*5+i]
            if data == nil then
                break
            end
            local id = data[1]
            local num = data[2]
            local item = {dmt={{}}}
            item.dmt[1][""..id] = num
            local reward = FormatItem(item)[1]
            local cb = function()
                
            end
            local showTips = nil
            if string.sub(id,1,1) == "f" then
                cb = function()
                    dormitoryVoApi:showCompose(self.layerNum+1,CCSizeMake(540,600),self,id)
                end
                showTips = false
            end
            G_addItem(cell,self.layerNum,ccp(126*i-58,55),100,reward,{anchorCcp=ccp(0.5,0.5),isShowNum=true,numSize=20,callFun=cb,isShowTip=showTips})
        end
    end
end