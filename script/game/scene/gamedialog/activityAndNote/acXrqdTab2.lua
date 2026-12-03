acXrqdTab2=commonDialog:new()

function acXrqdTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acXrqdTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acXrqdTab2:initTableView()
    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkg = G_addGroup_acTop(self.bgLayer, "xrqd_tab2", self.layerNum, 0, vo.st, vo.et-24*3600, 1)

    local sy = bkg:getPositionY()-bkg:getContentSize().height-32
    local rd = FormatItem( {xrqd={{xrqd_a1=1,index=1}}}, true ,true)[1]
    local sp1 = G_addItem(self.bgLayer, self.layerNum, ccp(100,sy), 65, rd, {isNoBg=true})
    self.lb1 = G_addLb(self.bgLayer, ccp(sp1:getPositionX()+sp1:getContentSize().width,sp1:getPositionY()), vo.xrqd_a1, 22)

    local rd2 = FormatItem( {xrqd={{xrqd_a2=1,index=1}}}, true ,true)[1]
    local sp2 = G_addItem(self.bgLayer, self.layerNum, ccp(400,sy), 65, rd2, {isNoBg=true})
    self.lb2 = G_addLb(self.bgLayer, ccp(sp2:getPositionX()+sp2:getContentSize().width,sp2:getPositionY()), vo.xrqd_a2, 22)

    sy = sy - 40
    local cellH=160
    local len=#cfg.taskList3+2
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addScale9Sp(self.bgLayer, ccp(10, 20), "acXrqd_kuang.png", CCRect(5,6,1,1), CCSizeMake(G_VisibleSizeWidth-20, sy-20+10) )
    self.tv = G_addTv(self.bgLayer, ccp(0,25), self.layerNum, CCSizeMake(G_VisibleSizeWidth, sy-20), callFun, callFun2, cellH, len)

end

function acXrqdTab2:tvHandler(cell,idx,cellH)
    local vo=acXrqdVoApi:getAcVo()

    local bkgStr = idx<2 and "acXrqd_cellBkg2.png" or "acXrqd_cellBkg1.png"
    local bkg = G_addScale9Sp(cell, ccp(20, cellH), bkgStr, CCRect(10,10,1,1), CCSizeMake(600,cellH-5), {anchorCcp=ccp(0,1)} )

    if idx==0 then
        local taskStr=getlocal("ac_xrqd_lab20")
        local rd = FormatItem( {xrqd={{xrqd_a1=1,index=1}}}, true ,true)[1]
        G_addItem(bkg, self.layerNum, ccp(20,cellH*0.5), 100, rd)
        G_addWrapLb(bkg, ccp(150,cellH*0.5), taskStr, G_getLS(22,18), 400)
        return
    elseif idx==1 then
        local taskStr=getlocal("ac_xrqd_lab21")
        local rd = FormatItem( {xrqd={{xrqd_a2=1,index=1}}}, true ,true)[1]
        G_addItem(bkg, self.layerNum, ccp(20,cellH*0.5), 100, rd)
        G_addWrapLb(bkg, ccp(150,cellH*0.5), taskStr, G_getLS(22,18), 400)
        return
    end

    local cfg=vo.acCfg.taskList3[idx-1]
    local info=vo.tk.t3[idx-1] or {0,0}
    local canDrawNum=info[1]
    local needNum=cfg.num
    local curNum=info[2]
    local maxNum=cfg.limit

    local taskStr=G_getTaskName(cfg.type,{needNum})
    local rd = FormatItem( cfg.r, true ,true)[1]
    G_addItem(bkg, self.layerNum, ccp(20,cellH*0.5), 100, rd, {isShowNum=true})
    G_addWrapLb(bkg, ccp(135,cellH*0.5), taskStr, G_getLS(22,18), 400)

    local function btnHandler(a,b,tag)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xrqd then
                acXrqdVoApi:updateData(sData.data.xrqd) 
                FormatItem2(sData.data.xrqd.reward, true ,true)
                self:updateUI()
            end
        end
        socketHelper:xrqd_t3(idx-1,canDrawNum,realSwitchSubTab)
    end
    local function gotoHandler()
        G_goToDialog("gb",self.layerNum,true)
    end
    local function buyHandler()
        local function callFun()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.xrqd then
                    acXrqdVoApi:updateData(sData.data.xrqd) 
                    FormatItem2(sData.data.xrqd.reward, true ,true)

                    local diffGems = playerVoApi:getGems()-cfg.num
                    playerVoApi:setValue("gems",diffGems)
                    self:updateUI()
                end
            end
            socketHelper:xrqd_t3(1,1,realSwitchSubTab)
        end
        G_checkGem(cfg.num,getlocal("ac_jhxg_lb4",{cfg.num}),self.layerNum,callFun)
    end

    local posTb=ccp(bkg:getContentSize().width-10,cellH*0.5-20)
    local btn
    if cfg.type=="jydlb" then
        btn=G_addBtn(bkg, self.layerNum, posTb, getlocal("buy"), "BtnOkSmall.png", "BtnOkSmall_Down.png", buyHandler, {anchorCcp=ccp(1,0.5)})
    else
        if canDrawNum>0 then
            btn=G_addBtn(bkg, self.layerNum, posTb, getlocal("ac_allianceshare_lab4",{canDrawNum}), "BtnOkSmall.png", "BtnOkSmall_Down.png", btnHandler, {anchorCcp=ccp(1,0.5)})
        else
            btn=G_addBtn(bkg, self.layerNum, posTb, getlocal("ac_lighttower_tab1_btn2"), "BtnOkSmall.png", "BtnOkSmall_Down.png", gotoHandler, {anchorCcp=ccp(1,0.5)})
        end
    end

    btn:setScale(0.8)
    if acXrqdVoApi:isOver()==true or curNum>=maxNum then
        btn:setEnabled(false)
    end

    local str=getlocal("ac_redbagback_lb3",{maxNum-curNum,maxNum})
    G_addLb(bkg, ccp(bkg:getContentSize().width-80,cellH*0.5+30), str, 22, {anchorCcp=ccp(0.5,0.5)})
end

function acXrqdTab2:updateUI()
    local vo = acXrqdVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)

            self.lb1:setString(vo.xrqd_a1)
            self.lb2:setString(vo.xrqd_a2)
        end
    end
end

function acXrqdTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
