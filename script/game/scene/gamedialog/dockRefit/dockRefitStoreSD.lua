
-- 船坞改造厂 材料仓库
dockRefitStoreSD=newSmallDialog:new()

function dockRefitStoreSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function dockRefitStoreSD:dispose()

end

function dockRefitStoreSD:initOtherParams(params)
    
end

function dockRefitStoreSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function dockRefitStoreSD:initLayer(layer)
    local cellHeight = 100
    local oneRowNum = 5
    local dataList = dockRefitVoApi:getStorePropList()
    local cellNum = math.ceil(SizeOfTable(dataList)/oneRowNum)
    local listTv = nil
    local posXTb = G_getIconSequencePosx(2,cellHeight,self.conW/2,oneRowNum)
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            for k = 1, oneRowNum, 1 do
                local index = idx*oneRowNum + k
                local cellData = dataList[index]
                if cellData then
                    local itemIconSp,itemIconScale = G_addItem(cell, self.layerNum, ccp(posXTb[k],cellHeight/2), 80, cellData, {callFun=checkTvScroll,anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true})
                    
                    if cellData.eType == "f" and dockRefitVoApi:checkCanDecompose(cellData.key) == true then
                        local cfg = dockRefitVoApi:getCfg("fragList")[cellData.key]
                        local getProp = FormatItem(cfg.decompose,nil,true)[1]
                        local function clickDecomposeHandler()
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            local function selectNumCallBack(selectNum)
                                local function confirm()
                                    local function requestCallBack()
                                        G_showTipsDialog(getlocal("tender_prop_sale_ok"))
                                        dataList = dockRefitVoApi:getStorePropList()
                                        FormatItem2(cfg.decompose,nil,true,selectNum,self.bgLayer)
                                        G_showLoginLoading()
                                        if listTv then
                                            local recordPoint = listTv:getRecordPoint()
                                            listTv:reloadData()
                                            listTv:recoverToRecordPoint(recordPoint)
                                        end
                                        G_cancleLoginLoading()
                                    end
                                    dockRefitVoApi:requestFragmentDecompose(requestCallBack,cellData.key,selectNum)
                                end
                                G_showSureAndCancle2(self.layerNum+2,getlocal("dockRefit_decomposePrompt",{selectNum,cellData.name,getProp.name,getProp.num*selectNum}),confirm)
                            end
                            local params = {} -- newSmall的基础参数
                            params.layerNum = self.layerNum + 1
                            params.titleStr = getlocal("dockRefit_decomposeSelectNum")
                            params.width = 540
                            params.height = 400
                            params.jpgBg = true

                            params.dataTb = {} -- newSmall的特殊处理参数
                            params.dataTb.selectCallBack = selectNumCallBack
                            params.dataTb.item = cellData
                            params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("decompose")}
                            params.dataTb.selectMax = cellData.num
                            params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                            -- params.dataTb.costItem = { pic = expCostItem.pic, num = expCostItem.num, scale = 0.35}
                            G_showSelectNumNewSD(params)
                        end
                        local touchSp = G_addScale9Sp(itemIconSp, getCenterPoint(itemIconSp), "BlackAlphaBg.png", CCRect(19, 19, 2, 2), CCSizeMake(G_getW(itemIconSp),G_getH(itemIconSp)), {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=clickDecomposeHandler, childNum=10, touchNum=4})
                        
                        G_addWrapLb(touchSp, getCenterPoint(touchSp), getlocal("dockRefit_decomposeCan"), G_getLS(20,16), 75, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen, isBold=true})
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    if cellNum < 1 then
        G_addWrapLb(layer, ccp(self.conW/2,self.conH/2), getlocal("bestMixer_item_no"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end
end


