acQsjcScDialog = commonDialog:new()

function acQsjcScDialog:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acQsjcScDialog:initTableView()
    self.panelLineBg:setVisible(false)
    G_addSp_noPlist(self.bgLayer,"public/acQsjc/ac_qsjc_bg.jpg",ccp(0,G_SH),{anchorCcp=ccp(0,1)})
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
            self.scInfo = {}
            for k,v in pairs(sData.data) do
                local info = {}
                info.date = cfg.guessEDate[tonumber(RemoveFirstChar(k))]
                info.races = {}
                for k1,v1 in pairs(v) do
                    local race = {}
                    race.t1 = v1[1]
                    race.t2 = v1[2]
                    race.index = v1[3]
                    race.stage = cfg.guessList[k][k1].group
                    race.cfg = G_clone(cfg.guessList[k][k1])
                    local time = G_clone(acQsjcVoApi:getGameTime(cfg.guessList[k][k1]))
                    local hour = time[1]
                    local min = time[2]
                    -- if G_isGermony() then
                    --     hour = hour-6
                    --     if hour < 0 then
                    --         hour = hour + 24
                    --     end
                    -- end
                    time[1] = hour
                    time[2] = min
                    race.time = time
                    table.insert(info.races,race)
                end
                local comp = function(a,b)
                    local i1 = a.index
                    local i2 = b.index
                    return i1 < i2
                end
                table.sort(info.races,comp)
                table.insert(self.scInfo,info)
            end
            local comp1 = function(a,b)
                if a.date and b.date then
                    if a.date[1] ~= b.date[1] then
                        return a.date[1] < b.date[1]
                    else
                        return a.date[2] < b.date[2]
                    end
                end
                return true
            end
            table.sort(self.scInfo,comp1)
            self:initTitle()
        end
    end
    socketHelper:qsjc_getSc(realSwitchSubTab)
end

function acQsjcScDialog:initTitle()
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    local function close()
        PlayEffect(audioCfg.mouseClick,self.resetVolume)    
        return self:close()
    end
    local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-25,G_SH-10), "", "ac_qsjc_cha.png", "ac_qsjc_cha.png", close, {anchorCcp=ccp(1, 1), childNum=1, touchNum=4})
    self.closeBtnItem = btnClose
    self.closeBtn = btnMenu
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()
    G_addSp(self.bgLayer,ccp(10,G_SH-70),"ac_qsjc_jjBg.png",{anchorCcp=ccp(0,1)})
    -- G_addWrapLb(self.bgLayer,ccp(40,G_SH-70),getlocal("ac_qsjc_scjj"),18,560,{anchorCcp=ccp(0,1)})
    G_addLabelView(self.bgLayer,self.layerNum,ccp(40,G_SH-200),CCSizeMake(560,130),getlocal(G_isZhCNorZhTW() and "ac_qsjc_scjj_1" or "ac_qsjc_scjj",{100,1,100,1}),{anchorCcp=ccp(0,1)})

    self.curPage = 1
    
    G_addLb(self.bgLayer,ccp(320,G_SH-226),getlocal("ac_qsjc_scDays",{10}),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(58,96,83)})

    G_addSp(self.bgLayer,ccp(320,G_SH-266),"ac_qsjc_gameDateBg.png",{anchorCcp=ccp(0.5,0.5)})

    self.dateLb = G_addLb(self.bgLayer,ccp(320,G_SH-266),getlocal("ac_qsjc_day",{self.scInfo[self.curPage].date[1],self.scInfo[self.curPage].date[2]}),18,{anchorCcp=ccp(0.5,0.5)})

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end

    local lenFunc = function()
        return #self.scInfo[self.curPage].races
    end

    self.tv = G_addTv(self.bgLayer,ccp(10,100),self.layerNum,CCSizeMake(620,G_SH-406),callfun,callfun2,120,1,{anchorCcp=ccp(0,0),getLenFun=lenFunc})

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #self.scInfo
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(60,60)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local btnImg = "ac_qsjc_btnChange.png"
            if self.curPage == idx+1 then
                btnImg = "ac_qsjc_btnChange_down.png"
            end
            local cb = function()
                print(idx+1)
                self.curPage = idx+1
                self.tv:reloadData()
                self.btnList:reloadData()
                self.dateLb:setString(getlocal("ac_qsjc_day",{self.scInfo[self.curPage].date[1],self.scInfo[self.curPage].date[2]}))
            end
            G_addBtn(cell,self.layerNum,ccp(30,30),"",btnImg,btnImg,cb,{anchorCcp=ccp(0.5,0.5),touchNum=9})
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
    self.btnList = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(600,60),nil)
    self.btnList:setPosition(20+30*(10-#self.scInfo),20)
    self.btnList:setAnchorPoint(ccp(0,0))
    self.btnList:setTableViewTouchPriority(-(self.layerNum)*20-8)
    self.bgLayer:addChild(self.btnList,1)
end

function acQsjcScDialog:tvHandler(cell,idx,cellH)
    G_addSp(cell,ccp(310,60),"ac_qsjc_gameBg2.png",{anchorCcp=ccp(0.5,0.5)})
    local race = self.scInfo[self.curPage].races[idx+1]
    G_addLb(cell,ccp(310,100),getlocal("ac_qsjc_stage"..race.stage),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(58,96,83)})
    G_addLb(cell,ccp(310,60),"VS",32,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(188,0,48)})
    local hStr = ""..race.time[1]
    local mStr = ":00"
    if race.time[1] < 10 then
        hStr = "0"..race.time[1]
    end
    if race.time[2] > 0 then
        mStr = ":"..race.time[2]
    end

    G_addLb(cell,ccp(310,25),hStr..mStr,20,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(58,96,83)})
    if race.cfg.nextDays and G_isGermony() == false then
        G_addLb(cell,ccp(350,35),"+1",18,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlack})
    end


    G_addSp(cell,ccp(170,60),"ac_qsjc_flag"..race.t1..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(cell,ccp(450,60),"ac_qsjc_flag"..race.t2..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(50,60),getlocal("ac_qsjc_country"..race.t1),18,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(570,60),getlocal("ac_qsjc_country"..race.t2),18,{anchorCcp=ccp(0.5,0.5)})
end