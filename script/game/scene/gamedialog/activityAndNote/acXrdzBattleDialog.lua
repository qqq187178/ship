acXrdzBattleDialog = commonDialog:new()

function acXrdzBattleDialog:new(data,event,report,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.data = data
    self.event = event
    self.report = report
    self.parent = parent
    return nc
end

function acXrdzBattleDialog:initTableView()
    G_addSp_noPlist(self.bgLayer,"public/acXrdz/acXrdz_bkg2.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})
    self.panelLineBg:setVisible(false) 
    self:initTitle()
end

function acXrdzBattleDialog:initTitle()
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()
    
    -- self.data = vo.curRoom
    if self.data == nil then
        self.data = {
            {
                "202-15004",
                0,
                "玩家名字七个字",
                0,
                0
            },
            {
                "202-15004",
                0,
                "玩家名字七个字",
                0,
                0
            },
            {
                "202-15004",
                0,
                "玩家名字七个字",
                0,
                0
            },
            {
                "202-15004",
                0,
                "玩家名字七个字",
                0,
                0
            },
        }
    end

    self.nameList = {}
    self.serverList = {}
    self.jdList = {}
    self.snowMans = {}
    self.snowManParts = {}
    self.snowManDone = {}
    self.animShowed = {0,0,0,0}
    G_addSp(self.bgLayer,ccp(200,G_SH-150),"ac_xrdz_jt.png",{anchorCcp=ccp(0.5,0.5)})
    local posTb = {
        ccp(200,G_SH-320),
        ccp(440,G_SH-320),
        ccp(200,G_SH-600),
        ccp(440,G_SH-600),
    }
    for i=1,4,1 do
        if self.data[i] == nil then
            break
        end
        local name = self.data[i][3]
        if self.data[i][6] and self.data[i][6]~=0 and self.data[i][7] and self.data[i][7]~=0 and self.data[i][8] and self.data[i][8]~=0 then
            name=acXrdzVoApi:getRobotName(self.data[i][6],self.data[i][7],self.data[i][8])
        end
        self.nameList[i] = G_addLb(self.bgLayer,ccp(posTb[i].x,posTb[i].y+100),name,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        self.serverList[i] = G_addLb(self.bgLayer,ccp(posTb[i].x,posTb[i].y+120),self.data[i][1],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        self.jdList[i] = G_addLb(self.bgLayer,ccp(posTb[i].x,posTb[i].y+140),self.data[i][4].."/50",G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(101,227,254)})

        self.snowMans[i] = G_addSp(self.bgLayer,posTb[i],"ac_xrdz_xr.png",{anchorCcp=ccp(0.5,0.5)})

        self.snowManParts[i] = {}
        for j=1,4,1 do
            self.snowManParts[i][j] = G_addSp(self.bgLayer,posTb[i],"ac_xrdz_xrPart"..i.."_"..j..".png",{anchorCcp=ccp(0.5,0.5)})
            self.snowManParts[i][j]:setVisible(false)
        end
        self.snowManDone[i] = G_addSp(self.bgLayer,posTb[i],"ac_xrdz_complete.png",{anchorCcp=ccp(0.5,0.5)})
        G_addOneEff(self.snowManDone[i],ccp(109,104),8,"ac_xrdz_doneEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
        self.snowManDone[i]:setVisible(false)
    end

    self.diceNode = CCNode:create()
    self.diceNode:setPosition(0,0)
    self.bgLayer:addChild(self.diceNode)

    self.eventNode = CCNode:create()
    self.eventNode:setPosition(0,0)
    self.bgLayer:addChild(self.eventNode)

    local cb = function(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xrdz then
            acXrdzVoApi:updateData(sData.data.xrdz)
            if sData.data.xrdz.step then
                self:addMyJd(sData.data.xrdz.step)
                G_addOneEff(self.bgLayer,posTb[1],10,"ac_xrdz_addJd",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                self.randBtn:setVisible(false)
                self.randSp:setVisible(true)
                local addSp = G_addSp(self.bgLayer,ccp(posTb[1].x-20,posTb[1].y),"ac_xrdz_add.png",{anchorCcp=ccp(0.5,0.5)})
                local addNum = G_addSp(self.bgLayer,ccp(posTb[1].x+20,posTb[1].y),"ac_xrdz_num"..sData.data.xrdz.step..".png",{anchorCcp=ccp(0.5,0.5)})
                local callback = function()
                    self.randBtn:setVisible(true)
                    self.randSp:setVisible(false)
                    addSp:removeFromParentAndCleanup(true)
                    addNum:removeFromParentAndCleanup(true)
                    if self.animLayer then
                        self.animLayer:removeFromParentAndCleanup(true)
                    end
                    if sData.data.xrdz.event then
                        self.event = tonumber(RemoveFirstChar(sData.data.xrdz.event))
                        self.report = sData.data.xrdz.report
                        if self.event == 1 or self.event == 2 or self.event == 3 or self.event == 4 or self.event == 5 or self.event == 6 then
                            self:showEvent()
                        end
                    end
                    if sData.data.xrdz.finish then
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzEndDialog"
                        self.data = sData.data.xrdz.memlist
                        local openDialog=acXrdzEndDialog:new(self.data,sData.data.xrdz.drawTimes,sData.data.xrdz.f[tostring(math.floor((base.serverTime-vo.st)/86400)+1)])
                        local sd = openDialog:init(self.layerNum+1,CCSizeMake(540,720),self)
                        sceneGame:addChild(sd,self.layerNum+1) 
                        self:close()
                    end
                end
                G_addOneEff(self.diceNode,ccp(0,0),10,"ac_xrdz_randEff",{anchorCcp=ccp(0,0),callBack=callback,isOne=true,isblend=false})
            end
            if sData.data.xrdz.reward then
                FormatItem2(sData.data.xrdz.reward,true,true)
                if self.parent then
                    self.parent.redPoint:setVisible(true)
                end
            end
        else
            if self.animLayer then
                self.animLayer:removeFromParentAndCleanup(true)
            end
        end
    end
    if cfg.isAppointed == 1 then
        local appoint1 = function()
            print("指定骰子1")
            local nilFunc = function()
                do return end
            end
            self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=nilFunc,layerNum=self.layerNum+1,touchNum=10})
            socketHelper:xrdz_lottery(1,cb)
        end
        G_addBtn(self.diceNode,self.layerNum,ccp(150,280),"","ac_xrdz_dice1.png","ac_xrdz_dice1.png",appoint1,{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.diceNode,ccp(150,220),"ac_xrdz_numBg.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.diceNode,ccp(150,220),"1",20,{anchorCcp=ccp(0.5,0.5)})
        
        local appoint2 = function()
            print("指定骰子2")
            local nilFunc = function()
                do return end
            end
            self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=nilFunc,layerNum=self.layerNum+1,touchNum=10})
            socketHelper:xrdz_lottery(2,cb)
        end
        G_addBtn(self.diceNode,self.layerNum,ccp(250,280),"","ac_xrdz_dice2.png","ac_xrdz_dice2.png",appoint2,{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.diceNode,ccp(250,220),"ac_xrdz_numBg.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.diceNode,ccp(250,220),"2",20,{anchorCcp=ccp(0.5,0.5)})
        
        local appoint3 = function()
            print("指定骰子3")
            local nilFunc = function()
                do return end
            end
            self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=nilFunc,layerNum=self.layerNum+1,touchNum=10})
            socketHelper:xrdz_lottery(3,cb)
        end
        G_addBtn(self.diceNode,self.layerNum,ccp(350,280),"","ac_xrdz_dice3.png","ac_xrdz_dice3.png",appoint3,{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.diceNode,ccp(350,220),"ac_xrdz_numBg.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.diceNode,ccp(350,220),"3",20,{anchorCcp=ccp(0.5,0.5)})
    end
    
    local random = function()
        print("随机骰子")
        local nilFunc = function()
            do return end
        end
        self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=nilFunc,layerNum=self.layerNum+1,touchNum=10})
        socketHelper:xrdz_lottery(0,cb)
    end
    
    local rPosX = 480
    if cfg.isAppointed == 0 then
        rPosX = 320
    end

    self.randBtn = G_addBtn(self.diceNode,self.layerNum,ccp(rPosX,280),"","ac_xrdz_dice0.png","ac_xrdz_dice0.png",random,{anchorCcp=ccp(0.5,0.5)})
    self.randBtn:setVisible(true)
    G_addSp(self.diceNode,ccp(rPosX,220),"ac_xrdz_numBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.diceNode,ccp(rPosX,220),getlocal("ac_xrdz_randDice",{1,4}),20,{anchorCcp=ccp(0.5,0.5)})
    self.randSp = G_addSp(self.diceNode,ccp(rPosX,280),"ac_xrdz_dice.png",{anchorCcp=ccp(0.5,0.5)})
    self.randSp:setVisible(false)
    -- self.chanzi = G_addSp(self.diceNode,ccp(0,0),"ac_xrdz_randEff1.png",{anchorCcp=ccp(0,0)})
    
    if self.event == nil or self.event == 0 then
        self.event = 0
        self.eventNode:setVisible(false)
    else
        self:showEvent()
    end

    local endgame = function()
        local cb0 = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.xrdz then
                    acXrdzVoApi:updateData(sData.data.xrdz)
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzEndDialog"
                    self.data = sData.data.xrdz.memlist
                    local openDialog=acXrdzEndDialog:new(self.data,sData.data.xrdz.drawTimes,sData.data.xrdz.f[tostring(math.floor((base.serverTime-vo.st)/86400)+1)])
                    local sd = openDialog:init(self.layerNum+1,CCSizeMake(540,720),self,true)
                    sceneGame:addChild(sd,self.layerNum+1) 
                    self:close()
                end
            end
            socketHelper:xrdz_over(cb)
        end
        local nilFunc = function()
            
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cb0,getlocal("dialog_title_prompt"),getlocal("ac_xrdz_jsdj"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(320,60),getlocal("ac_zshp_rebegin"),"newUI_btn10.png","newUI_btn10.png",endgame,{anchorCcp=ccp(0.5,0.5),scale=0.56,fsize=G_getLS(30,26)})

end

function acXrdzBattleDialog:addMyJd(addnum)
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()
    print(addnum)
    self.data[1][4] = self.data[1][4] + addnum
    self.jdList[1]:setString(self.data[1][4].."/50")
    if self.data[1][4] >= 50 then
        self.jdList[1]:setString(getlocal("activity_jinjiezhuangbei_2"))
        self.jdList[1]:setColor(G_ColorGreenNew)
    end
end

function acXrdzBattleDialog:showEvent()
    self:initEvent(self.event)
    self.eventNode:setVisible(true)
    -- self.eventLb:setString(getlocal("ac_xrdz_event"..self.event))
    self.diceNode:setVisible(false)
end

function acXrdzBattleDialog:showDice()
    self.eventNode:setVisible(false)
    self.diceNode:setVisible(true)
end

function acXrdzBattleDialog:refreshData(data)
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()
    self.data = data
    G_dayin(self.data)
    for i=1,4,1 do
        if self.jdList and self.jdList[i] then
            self.jdList[i]:setString(self.data[i][4].."/50")

            if self.data[i][4] >= 50 then
                self.jdList[i]:setString(getlocal("activity_jinjiezhuangbei_2"))
                self.jdList[i]:setColor(G_ColorGreenNew)
            end
            for j=1,4,1 do
                if self.data[i][4] >= cfg.part[j] then
                    self.snowManParts[i][j]:setVisible(true)
                else
                    self.snowManParts[i][j]:setVisible(false)
                end
                if self.data[i][4] >= 50 then
                    self.snowManDone[i]:setVisible(true)
                    if self.animShowed[i] == 0 then
                        self.animShowed[i] = 1
                        G_addOneEff(self.snowManDone[i],ccp(109,104),8,"ac_xrdz_doneEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
                    end
                else
                    self.snowManDone[i]:setVisible(false)
                end
            end
        end
        
    end
end

function acXrdzBattleDialog:tick()
    local cb = function(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xrdz then
            acXrdzVoApi:updateData(sData.data.xrdz)
            if sData.data.xrdz.memlist then
                self.data=sData.data.xrdz.memlist
                self:refreshData(self.data)
            end
        end
    end
    socketHelper:xrdz_query(cb)
end

function acXrdzBattleDialog:initEvent(event)
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()
    self.eventNode:removeAllChildrenWithCleanup(true)
    if event == 1 then
        G_addScale9Sp(self.eventNode,ccp(320,300),"ac_xrdz_eventBg.png",CCRect(260,105,1,1),CCSizeMake(535,300),{anchorCcp=ccp(0.5,0.5)})
        local randNum = math.ceil(math.random(1,#cfg.mathData))
        local data = cfg.mathData[randNum]

        G_addWrapLb(self.eventNode,ccp(320,420),getlocal("ac_xrdz_math"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,1),lbType="center"})
        G_addWrapLb(self.eventNode,ccp(320,380),data.question,G_getLS(20,16),400,{anchorCcp=ccp(0.5,1),lbType="center"})
        self.selected = 0
        self.checkedList = {}
        local posTb = {ccp(100,280),ccp(100,240),ccp(100,200)}

        local shuffle = function(t)
            if type(t)~="table" then
                return
            end
            local tab={}
            local index=1
            while #t~=0 do
                local n=math.random(0,#t)
                if t[n]~=nil then
                    tab[index]=t[n]
                    table.remove(t,n)
                    index=index+1
                end
            end
            return tab
        end
        local posTb1 = shuffle(G_clone(posTb))

        local xxList = {"A","B","C"}
        local confirm = function()
            if self.selected ~= data.answer then
                G_showTipsDialog(getlocal("ac_xrdz_wrong"))
            else
                self:showDice()
                G_showTipsDialog(getlocal("ac_xrdz_jxzz"))
                -- self:close()
            end
        end
        for i=1,3,1 do
            local select = function()
                self.selected = i
                for k,v in pairs(self.checkedList) do
                    if k == i then
                        v:setVisible(true)
                    else
                        v:setVisible(false)
                    end
                end
                confirm()
            end
            G_addBtn(self.eventNode,self.layerNum,ccp(80,posTb1[i].y),"","ac_xrdz_check.png","ac_xrdz_check.png",select,{anchorCcp=ccp(0,0.5)})
            self.checkedList[i] = G_addSp(self.eventNode,ccp(80,posTb1[i].y),"ac_xrdz_checked.png",{anchorCcp=ccp(0,0.5)})
            self.checkedList[i]:setVisible(false)
            G_addWrapLb(self.eventNode,ccp(150,posTb1[i].y),data["answer"..i],G_getLS(20,16),400,{anchorCcp=ccp(0,0.5)})
            G_addLb(self.eventNode,ccp(90,posTb[i].y),xxList[i],20,{anchorCcp=ccp(0.5,0.5),childNum=5})
        end

        -- G_addBtn(self.eventNode,self.layerNum,ccp(480,240),getlocal("confirm"),"ac_xrdz_choosed.png","ac_xrdz_choosed.png",confirm,{anchorCcp=ccp(0.5,0.5)})
    elseif event == 2 then
        G_addScale9Sp(self.eventNode,ccp(320,300),"ac_xrdz_eventBg.png",CCRect(260,105,1,1),CCSizeMake(535,300),{anchorCcp=ccp(0.5,0.5)})
        local randNum = math.ceil(math.random(1,#cfg.questionData))
        local data = cfg.questionData[randNum]

        G_addWrapLb(self.eventNode,ccp(320,430),getlocal(data.question),G_getLS(20,16),400,{anchorCcp=ccp(0.5,1),lbType="center"})
        self.selected = 0
        self.checkedList = {}
        local posTb = {ccp(100,280),ccp(100,240),ccp(100,200)}

        local shuffle = function(t)
            if type(t)~="table" then
                return
            end
            local tab={}
            local index=1
            while #t~=0 do
                local n=math.random(0,#t)
                if t[n]~=nil then
                    tab[index]=t[n]
                    table.remove(t,n)
                    index=index+1
                end
            end
            return tab
        end
        local posTb1 = shuffle(G_clone(posTb))

        local confirm = function()
            if self.selected ~= data.answer then
                G_showTipsDialog(getlocal("ac_xrdz_wrong"))
            else
                self:showDice()
                G_showTipsDialog(getlocal("ac_xrdz_jxzz"))
                -- self:close()
            end
        end
        local xxList = {"A","B","C"}
        for i=1,3,1 do
            local select = function()
                self.selected = i
                for k,v in pairs(self.checkedList) do
                    if k == i then
                        v:setVisible(true)
                    else
                        v:setVisible(false)
                    end
                end
                confirm()
            end
            G_addBtn(self.eventNode,self.layerNum,ccp(80,posTb1[i].y),"","ac_xrdz_check.png","ac_xrdz_check.png",select,{anchorCcp=ccp(0,0.5)})
            self.checkedList[i] = G_addSp(self.eventNode,ccp(80,posTb1[i].y),"ac_xrdz_checked.png",{anchorCcp=ccp(0,0.5)})
            self.checkedList[i]:setVisible(false)
            G_addWrapLb(self.eventNode,ccp(150,posTb1[i].y),getlocal(data["answer"..i]),G_getLS(20,16),400,{anchorCcp=ccp(0,0.5)})
            G_addLb(self.eventNode,ccp(90,posTb[i].y),xxList[i],20,{anchorCcp=ccp(0.5,0.5),childNum=5})
        end

        -- G_addBtn(self.eventNode,self.layerNum,ccp(480,240),getlocal("confirm"),"ac_xrdz_choosed.png","ac_xrdz_choosed.png",confirm,{anchorCcp=ccp(0.5,0.5)})
    elseif event == 3 then
        G_addScale9Sp(self.eventNode,ccp(320,300),"ac_xrdz_eventBg.png",CCRect(260,105,1,1),CCSizeMake(535,300),{anchorCcp=ccp(0.5,0.5)})
        local cardList = {
            {1,1,2,2,3,3},
            {1,1,2,2,4,4},
            {1,1,2,2,5,5},
            {1,1,3,3,4,4},
            {1,1,3,3,5,5},
            {1,1,4,4,5,5},
            {2,2,3,3,4,4},
            {2,2,3,3,5,5},
            {2,2,4,4,5,5},
            {3,3,4,4,5,5},
        }
        local cards = cardList[math.ceil(math.random(1,10))]
        local shuffle = function(t)
            if type(t)~="table" then
                return
            end
            local tab={}
            local index=1
            while #t~=0 do
                local n=math.random(0,#t)
                if t[n]~=nil then
                    tab[index]=t[n]
                    table.remove(t,n)
                    index=index+1
                end
            end
            return tab
        end
        local cards1 = shuffle(cards)

        G_addWrapLb(self.eventNode,ccp(320,350),getlocal("ac_xrdz_cardDesc"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

        local posTb = {
            ccp(120,260),
            ccp(200,260),
            ccp(280,260),
            ccp(360,260),
            ccp(440,260),
            ccp(520,260),
        }
    
        self.curcard = 0
        self.btnList = {}
    
        self.opencard = {0,0,0,0,0,0}

        for i=1,6,1 do
            G_addSp(self.eventNode,posTb[i],"ac_xrdz_card"..cards1[i]..".png",{anchorCcp=ccp(0.5,0.5)})
            local open = function()
                if self.opencard[i] == 1 then
                    do return end
                end
                self.btnList[i]:setOpacity(0)
                if self.curcard == 0 then
                    self.opencard[i] = 1
                    self.curcard = i
                else
                    if cards1[self.curcard] == cards1[i] then
                        self.opencard[i] = 1
                        self.curcard = 0
                    else
                        local fade1 = CCFadeTo:create(1,255)
                        local fade2 = CCFadeTo:create(1,255)
                        self.btnList[self.curcard]:runAction(fade1)
                        self.btnList[i]:runAction(fade2)
                        self.opencard[self.curcard] = 0
                        self.opencard[i] = 0
                        self.curcard = 0
                    end
                end
                local win = true
                for k,v in pairs(self.opencard) do
                    if v == 0 then
                        win = false
                    end
                end
                if win then
                    print("恭喜通关")
                    G_showTipsDialog(getlocal("ac_xrdz_jxzz"))
                    self:showDice()
                end
            end
            self.btnList[i] = G_addBtn(self.eventNode,self.layerNum,posTb[i],"","ac_xrdz_card.png","ac_xrdz_card.png",open,{anchorCcp=ccp(0.5,0.5)})
        end
    elseif event == 4 then
        G_addScale9Sp(self.eventNode,ccp(320,250),"ac_xrdz_eventBg.png",CCRect(260,105,1,1),CCSizeMake(535,200),{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.eventNode,ccp(320,310),"ac_xrdz_battle.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.eventNode,ccp(320,260),getlocal("ac_xrdz_battle"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        local battle = function()
            G_dayin(self.report)
            local report=self.report
            local data={data={report=report},isAttacker=true,isReport=true,battleType=57}
            local cb = function()
                self.report = nil
                self.event = 0
                self:showDice()
            end
            battleScene:initData(data,nil,cb)
        end
        G_addBtn(self.eventNode,self.layerNum,ccp(320,200),getlocal("confirm"),"ac_xrdz_choosed.png","ac_xrdz_choosed.png",battle,{anchorCcp=ccp(0.5,0.5)})
    elseif event == 5 then
        G_addScale9Sp(self.eventNode,ccp(320,250),"ac_xrdz_eventBg.png",CCRect(260,105,1,1),CCSizeMake(535,200),{anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(self.eventNode,ccp(320,270),getlocal("ac_xrdz_zjjd1"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        local addJd = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.xrdz then
                    self:showDice()
                    if sData.data.xrdz.memlist then
                        self.data=sData.data.xrdz.memlist
                        self:refreshData(self.data)
                    end
                    if sData.data.xrdz.randstep then
                        local posTb = {
                            ccp(200,G_SH-320),
                            ccp(440,G_SH-320),
                            ccp(200,G_SH-600),
                            ccp(440,G_SH-600),
                        }
                        if sData.data.xrdz.randstep > 0 then
                            G_addOneEff(self.bgLayer,posTb[1],10,"ac_xrdz_addJd",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        else
                            G_addOneEff(self.bgLayer,posTb[1],10,"ac_xrdz_minJd",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        end
                    end
                    G_showTipsDialog(getlocal("ac_xrdz_jxzz"))
                end
            end
            socketHelper:xrdz_setJd(cb)
        end
        G_addBtn(self.eventNode,self.layerNum,ccp(320,200),getlocal("confirm"),"ac_xrdz_choosed.png","ac_xrdz_choosed.png",addJd,{anchorCcp=ccp(0.5,0.5)})
    elseif event == 6 then
        G_addScale9Sp(self.eventNode,ccp(320,250),"ac_xrdz_eventBg.png",CCRect(260,105,1,1),CCSizeMake(535,200),{anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(self.eventNode,ccp(320,270),getlocal("ac_xrdz_zjjd2"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        local addJd = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.xrdz then
                    self:showDice()
                    if sData.data.xrdz.memlist then
                        self.data=sData.data.xrdz.memlist
                        self:refreshData(self.data)
                    end
                    if sData.data.xrdz.randstep and sData.data.xrdz.randidx then
                        local posTb = {
                            ccp(200,G_SH-320),
                            ccp(440,G_SH-320),
                            ccp(200,G_SH-600),
                            ccp(440,G_SH-600),
                        }
                        if sData.data.xrdz.randstep > 0 then
                            G_addOneEff(self.bgLayer,posTb[sData.data.xrdz.randidx],10,"ac_xrdz_addJd",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        else
                            G_addOneEff(self.bgLayer,posTb[sData.data.xrdz.randidx],10,"ac_xrdz_minJd",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        end
                    end
                    G_showTipsDialog(getlocal("ac_xrdz_jxzz"))
                end
            end
            socketHelper:xrdz_setJd(cb)
        end
        G_addBtn(self.eventNode,self.layerNum,ccp(320,200),getlocal("confirm"),"ac_xrdz_choosed.png","ac_xrdz_choosed.png",addJd,{anchorCcp=ccp(0.5,0.5)})
    end
end