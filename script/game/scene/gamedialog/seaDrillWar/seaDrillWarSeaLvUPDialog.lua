seaDrillWarSeaLvUPDialog = smallDialog:new()

function seaDrillWarSeaLvUPDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function seaDrillWarSeaLvUPDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("seaDrillWar_seaLvUp"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    self.infoNode = CCNode:create()
    self.infoNode:setPosition(0,0)
    self.bgLayer:addChild(self.infoNode)

    self:initSeaInfo()


    return self.dialogLayer
end

function seaDrillWarSeaLvUPDialog:initSeaInfo()
    self.infoNode:removeAllChildrenWithCleanup(true)
    -- G_addSp(self.infoNode,ccp(270,self.bgSize.height-50),"seaDrillWar_areaBkg.png",{anchorCcp=ccp(0.5,1),scale=0.9})
    G_addSp(self.infoNode,ccp(0,self.bgSize.height-50),"seaDrillWar_seaFlag.png",{anchorCcp=ccp(0,1)})

    G_addScale9Sp(self.infoNode,ccp(538,self.bgSize.height-55),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(370,210),{anchorCcp=ccp(1,1)})


    local sea = tonumber(seaDrillWarVoApi:getData("curSea"))

    local curLv = seaDrillWarVoApi:getData("curSeaLv")[sea]
    local seaCfg = seaDrillWarVoApi:getCfg("areaList")["ar"..sea][curLv]
    local attrCb = function()
        seaDrillWarVoApi:showAttrDetail(self.layerNum+1,ccp(320,G_SH/2))
    end

    if curLv < #seaDrillWarVoApi:getCfg("areaList")["ar"..sea] then
        G_addSp(self.infoNode,ccp(250,240),"seaDrillWar_curLv.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.infoNode,ccp(450,240),"seaDrillWar_nextLv.png",{anchorCcp=ccp(0.5,0.5)})
        
        G_addSp(self.infoNode,ccp(80,300),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.infoNode,ccp(80,300),"seaDrillWar_seaArea"..sea..".png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.infoNode,ccp(80,240),"LV"..curLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

        G_addLb(self.infoNode,ccp(75,195),getlocal("seaDrillWar_kezhi"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(115,195),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
        G_addSp(self.infoNode,ccp(115,195),"seaDrillWar_seaArea"..string.sub(seaCfg.restrainAid,3) ..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})

        G_addLb(self.infoNode,ccp(75,140),getlocal("seaDrillWar_beikezhi"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(115,140),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
        G_addSp(self.infoNode,ccp(115,140),"seaDrillWar_seaArea"..string.sub(seaCfg.beRestrainedAid,3) ..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})

        G_addLb(self.infoNode,ccp(250,330),"LV"..curLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        
        for k,v in pairs(seaCfg.baseAttr) do
            G_addLb(self.infoNode,ccp(230,320-45 * k),getlocal("purifying_common")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
            G_addSp(self.infoNode,ccp(250,320-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
            G_addLb(self.infoNode,ccp(270,320-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
        end

        G_addLb(self.infoNode,ccp(230,280-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(250,280-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(270,280-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr1),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
        G_addLb(self.infoNode,ccp(230,240-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(250,240-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(270,240-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr2),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

        local seaCfg2 = seaDrillWarVoApi:getCfg("areaList")["ar"..sea][curLv+1]
        G_addLb(self.infoNode,ccp(460,330),"LV"..curLv+1,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        for k,v in pairs(seaCfg2.baseAttr) do
            G_addLb(self.infoNode,ccp(440,320-45 * k),getlocal("purifying_common")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
            G_addSp(self.infoNode,ccp(460,320-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
            G_addLb(self.infoNode,ccp(480,320-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
        end
        
        G_addLb(self.infoNode,ccp(440,280-45 * #seaCfg2.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(460,280-45 * #seaCfg2.baseAttr),"newAttIcon_"..seaCfg2.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(480,280-45 * #seaCfg2.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg2.attr1),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
        G_addLb(self.infoNode,ccp(440,240-45 * #seaCfg2.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(460,240-45 * #seaCfg2.baseAttr),"newAttIcon_"..seaCfg2.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(480,240-45 * #seaCfg2.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg2.attr2),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

        self.p2Num = seaDrillWarVoApi:getData("p2")
        local sjFunc = function()
            if self.p2Num < FormatItem(seaCfg2.upProp)[1].num then
                local giftList = seaDrillWarVoApi:getCfg("giftList")
                local zgTimes = seaDrillWarVoApi:getData("zgTimes")
                local lqTimes = seaDrillWarVoApi:getData("lqTimes")
                if lqTimes[SizeOfTable(giftList)] < giftList["gf"..SizeOfTable(giftList)].limit then
                    seaDrillWarVoApi:showZg(self.layerNum+1,self,1)
                else
                    G_showTipsDialog(getlocal("backstage30055"))
                end
                do return end
            end
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                    eventDispatcher:dispatchEvent("seaDrillWar.startYX")
                    self:initSeaInfo()
                    G_showTipsDialog(getlocal("aiTroops_lb18"))
                end
            end
            socketHelper:seaDrillWar_levelUp(cb,"ar"..sea)
        end

        G_addSp(self.infoNode,ccp(350,230),"seaDrillWar_areaLvUp.png",{anchorCcp=ccp(0.5,0.5)})

        G_addItem(self.infoNode,self.layerNum,ccp(300,100),40,FormatItem(seaDrillWarVoApi:getCfg("upProp"))[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        self.p2NumLb = G_addLb(self.infoNode,ccp(340,100),self.p2Num.."/"..FormatItem(seaCfg2.upProp)[1].num,20,{anchorCcp=ccp(0.5,0.5)})

        local sjBtn = G_addBtn(self.infoNode,self.layerNum,ccp(320,60),getlocal("upgradeBuild"),"newUI_btn4.png","newUI_btn4.png",sjFunc,{anchorCcp=ccp(0.5,0.5)})

        local giftList = seaDrillWarVoApi:getCfg("giftList")
        local zgTimes = seaDrillWarVoApi:getData("zgTimes")
        local lqTimes = seaDrillWarVoApi:getData("lqTimes")
        
        local zgFunc = function()
            if lqTimes[SizeOfTable(giftList)] >= giftList["gf"..SizeOfTable(giftList)].limit then
                G_showTipsDialog(getlocal("backstage14006"))
                do return end
            end
            seaDrillWarVoApi:showZg(self.layerNum+1,self,1)
        end
        local zgBtn = G_addBtn(self.infoNode,self.layerNum,ccp(500,60),"","seaDrillWar_reward.png","seaDrillWar_reward.png",zgFunc,{anchorCcp=ccp(0.5,0.5)})
    
        for k,v in pairs(zgTimes) do
            if zgTimes[k] > lqTimes[k] then
                E_addEff1(zgBtn)
            end
        end

        local mjFunc = function()
            seaDrillWarVoApi:showLvMax(self.layerNum+1,ccp(320,G_SH/2),sea)
        end
        G_addBtn(self.infoNode,self.layerNum,ccp(self.bgSize.width-30,330),"","seaDrillWar_mjyl.png","seaDrillWar_mjyl.png",mjFunc,{anchorCcp=ccp(0.5,0.5),touchNum=11})
    
    else
        G_addSp(self.infoNode,ccp(360,240),"seaDrillWar_curLv.png",{anchorCcp=ccp(0.5,0.5)})
        
        G_addSp(self.infoNode,ccp(80,300),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.infoNode,ccp(80,300),"seaDrillWar_seaArea"..sea..".png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.infoNode,ccp(80,240),"LV"..curLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

        G_addLb(self.infoNode,ccp(75,195),getlocal("seaDrillWar_kezhi"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(115,195),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
        G_addSp(self.infoNode,ccp(115,195),"seaDrillWar_seaArea"..string.sub(seaCfg.restrainAid,3) ..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})

        G_addLb(self.infoNode,ccp(75,140),getlocal("seaDrillWar_beikezhi"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(115,140),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
        G_addSp(self.infoNode,ccp(115,140),"seaDrillWar_seaArea"..string.sub(seaCfg.beRestrainedAid,3) ..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})

        G_addLb(self.infoNode,ccp(360,330),"LV"..curLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        for k,v in pairs(seaCfg.baseAttr) do
            G_addLb(self.infoNode,ccp(340,320-45 * k),getlocal("purifying_common")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
            G_addSp(self.infoNode,ccp(360,320-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
            G_addLb(self.infoNode,ccp(380,320-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
        end

        G_addLb(self.infoNode,ccp(340,280-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(360,280-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(380,280-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr1),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
        G_addLb(self.infoNode,ccp(340,240-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(360,240-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(380,240-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr2),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

        G_addLb(self.infoNode,ccp(360,60),getlocal("alliance_lvmax"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
end