acJlxyBoxDialog = smallDialog:new()

function acJlxyBoxDialog:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.callBack=callBack

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acJlxyBoxDialog:init(layerNum, dialogSize)
    self.layerNum = layerNum
    self.dialogSize = dialogSize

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_jlxy_boxTitle"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addScale9Sp(self.bgLayer,ccp(5,self.bgSize.height-160),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(self.bgSize.width-10,self.bgSize.height-255),{anchorCcp=ccp(0,1)})

    local boxBg = G_addSp(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-50),"ac_jlxy_boxBg.png",{anchorCcp=ccp(0.5,1)})
    
    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, self.bgSize.height), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width, 50+G_getH(boxBg)), {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=4, opacity=0})

    local boxSp = G_addSp(boxBg,ccp(15, G_getH(boxBg)-10),"ac_jlxy_box.png",{anchorCcp=ccp(0, 1), childNum=1, scale=1.2})
    local lbBg = G_addSp(boxBg,ccp(65, 2),"ac_jlxy_lbBg.png",{anchorCcp=ccp(0.5, 0), childNum=2})
    self.selected = 0
    self.selectedTb = {}
    local boxNum = heroCollegeVoApi:getBoxNum()
    self.selNumLb = G_addLb(lbBg,getCenterPoint(lbBg),self.selected.."/"..boxNum,18,{anchorCcp=ccp(0.5,0.5)})

    G_addWrapLb(boxBg,ccp(150, G_getH(boxBg)-20),getlocal("ac_jlxy_boxDesc"),G_getLS(20,16),360,{anchorCcp=ccp(0,1)})

    local tvY = 100
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local boxArr = heroCollegeVoApi:getBoxListCfg()
    self.tv = G_addTv(self.bgLayer,ccp(0,tvY),self.layerNum,CCSizeMake(self.bgSize.width,self.bgSize.height-270),callFun,callFun2,175,math.ceil(#boxArr/3),{anchorCcp=ccp(0,0)})

    G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width, tvY), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=4})

    local openFunc = function()
        if self.selected == 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jlxy_qxzxyjl"),28)
        else
            local param = {}
            for k,v in pairs(self.selectedTb) do
                if v ~= nil then
                    table.insert(param,{k,v})
                end
            end
            G_dayin(param)
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.hero and sData.data.hero.ainfo then
                    G_dadian2("ac_jlxy_openBox",self.selected)
                    heroCollegeVoApi:formatData(sData.data.hero.ainfo)

                    if self.callBack then
                        self.callBack()
                    end

                    if sData.data.reward then
                        FormatItem2(sData.data.reward,true,true)
                    end
                    self:close()
                end
            end
            socketHelper:jlxy_boxReward(param,cb)
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(self.bgSize.width/2,50),getlocal("ac_jlxy_openBox"),"newUI_btn5.png","newUI_btn5.png",openFunc,{anchorCcp=ccp(0.5,0.5), touchNum=5})

    return self.dialogLayer
end

function acJlxyBoxDialog:tvHandler(cell,idx,cellH)
    local boxArr = heroCollegeVoApi:getBoxListCfg()
    local boxNum = heroCollegeVoApi:getBoxNum()
    for i=1,3,1 do
        local centerX = 180*i-90
        local curCfg = boxArr[idx*3+i]
        if curCfg == nil then
            break
        end
        local itemBg = G_addSp(cell,ccp(centerX,cellH/2),"ac_jlxy_itemBg1.png",{anchorCcp=ccp(0.5,0.5)})
        local itemBgW = G_getW(itemBg)
        local itemBgH = G_getH(itemBg)

        local itemInfo = FormatItem(curCfg.r)[1]
        G_addItem(itemBg,self.layerNum,ccp(itemBgW/2, itemBgH-68),80,itemInfo,{anchorCcp=ccp(0.5,0.5),isShowNum=true, childNum=1})

        -- 未获得将领的展示
        local heroVo = heroVoApi:getHeroByHid("h"..itemInfo.id)
        if heroVo then
        else
            local maskBg = G_addScale9Sp(itemBg,ccp(itemBgW/2, itemBgH-68),"BlackAlphaBg.png",CCRect(10, 10, 1, 1),CCSizeMake(80, 80),{anchorCcp=ccp(0.5,0.5), childNum=2})
            G_addWrapLb(maskBg, ccp(G_getW(maskBg)*0.5, G_getH(maskBg)*0.5), getlocal("heroMiniSter_lb44"), G_getLS(20, 18), G_getW(maskBg)-2, {anchorCcp=ccp(0.5,0.5), boldFlag=true, fColor=G_ColorRed, lbType="center"})
        end

        -- G_addSp(cell,ccp(centerX,40),"ac_jlxy_lbBg.png",{anchorCcp=ccp(0.5,0.5)})
        local btnY = itemBgH - 140
        local num = 0
        local numLb = G_addLb(itemBg,ccp(itemBgW/2, btnY),""..num,18,{anchorCcp=ccp(0.5,0.5)})
        local plus = function()
            if self.selected < boxNum then
                self.selected = self.selected+1
                self.selNumLb:setString(self.selected.."/"..boxNum)
                if self.selectedTb[curCfg.index] == nil then
                    self.selectedTb[curCfg.index]=0
                end
                self.selectedTb[curCfg.index] = self.selectedTb[curCfg.index]+1
                num = num+1
                numLb:setString(""..num)
            end
        end
        local minus = function()
            if self.selected > 0 and num > 0 then
                self.selected = self.selected-1
                self.selNumLb:setString(self.selected.."/"..boxNum)
                self.selectedTb[curCfg.index] = self.selectedTb[curCfg.index]-1
                num = num-1
                numLb:setString(""..num)                
            end
        end
        local mBtn = G_addBtn(itemBg,self.layerNum,ccp(32,btnY),"","ac_jlxy_btnMin.png","ac_jlxy_btnMin.png",minus,{anchorCcp=ccp(0.5,0.5)})
        local pBtn = G_addBtn(itemBg,self.layerNum,ccp(123,btnY),"","ac_jlxy_btnAdd.png","ac_jlxy_btnAdd.png",plus,{anchorCcp=ccp(0.5,0.5)})
    end
end